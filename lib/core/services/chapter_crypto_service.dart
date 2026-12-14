import 'package:flutter/services.dart';
import 'dart:convert';
import 'dart:io';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/exceptions.dart';

/// Representation of an AES-256-GCM encrypted and Gzip-compressed chapter envelope.
class EncryptedChapterEnvelope {
  final List<int> ciphertext;
  final List<int> nonce;
  final List<int> authTag;

  const EncryptedChapterEnvelope({
    required this.ciphertext,
    required this.nonce,
    required this.authTag,
  });
}

/// Parameters passed to background isolate for decryption and decompression.
class ChapterDecryptionParams {
  final List<int> ciphertext;
  final List<int> nonce;
  final List<int> authTag;
  final List<int> secretKeyBytes;
  final String sourceId;
  final String chapterUrl;

  const ChapterDecryptionParams({
    required this.ciphertext,
    required this.nonce,
    required this.authTag,
    required this.secretKeyBytes,
    required this.sourceId,
    required this.chapterUrl,
  });
}

/// Parameters passed to background isolate for compression and encryption.
class ChapterEncryptionParams {
  final List<String> paragraphs;
  final List<int> secretKeyBytes;
  final String sourceId;
  final String chapterUrl;

  const ChapterEncryptionParams({
    required this.paragraphs,
    required this.secretKeyBytes,
    required this.sourceId,
    required this.chapterUrl,
  });
}

final chapterCryptoServiceProvider = Provider<ChapterCryptoService>((ref) {
  return ChapterCryptoService();
});

/// Background Isolate Cryptographic & Decompression Service
/// Implements AES-256-GCM + Gzip in dedicated isolates (compute/Isolate.run)
class ChapterCryptoService {
  final List<int>? _provided;
  ChapterCryptoService({List<int>? masterKeyBytes})
      : _provided = masterKeyBytes;
  Future<List<int>>? _pendingKey;
  Future<List<int>> _offlineKey() async {
    if (_provided != null) return _provided;
    try {
      return await (_pendingKey ??= const MethodChannel('akashic.records/keys')
          .invokeMethod<Uint8List>('offlineKey')
          .then((key) => key!));
    } catch (_) {
      _pendingKey = null;
      rethrow;
    }
  }

  /// Format AAD as UTF-8 bytes of "${source_id}:${chapter_url}".
  static List<int> buildAad(String sourceId, String chapterUrl) {
    return utf8.encode('$sourceId:$chapterUrl');
  }

  /// Encrypt and compress paragraphs inside a background isolate.
  Future<EncryptedChapterEnvelope> encryptChapter({
    required List<String> paragraphs,
    required String sourceId,
    required String chapterUrl,
    List<int>? keyOverride,
  }) async {
    final params = ChapterEncryptionParams(
      paragraphs: paragraphs,
      secretKeyBytes: keyOverride ?? await _offlineKey(),
      sourceId: sourceId,
      chapterUrl: chapterUrl,
    );

    return compute(_encryptChapterIsolate, params);
  }

  /// Decrypt and decompress chapter envelope inside a background isolate.
  /// Throws [ChapterIntegrityException] on auth tag mismatch, wrong key, or tampered payload.
  Future<List<String>> decryptChapter({
    required List<int> ciphertext,
    required List<int> nonce,
    required List<int> authTag,
    required String sourceId,
    required String chapterUrl,
    List<int>? keyOverride,
  }) async {
    final params = ChapterDecryptionParams(
      ciphertext: ciphertext,
      nonce: nonce,
      authTag: authTag,
      secretKeyBytes: keyOverride ?? await _offlineKey(),
      sourceId: sourceId,
      chapterUrl: chapterUrl,
    );

    return compute(_decryptChapterIsolate, params);
  }

  /// Top-level function executed inside background isolate for encryption.
  static Future<EncryptedChapterEnvelope> _encryptChapterIsolate(
      ChapterEncryptionParams params) async {
    // 1. JSON encode paragraphs -> UTF-8 bytes
    final jsonStr = jsonEncode(params.paragraphs);
    final jsonBytes = utf8.encode(jsonStr);

    // 2. Gzip compress
    final compressedBytes = gzip.encode(jsonBytes);

    // 3. AES-256-GCM encrypt with AAD
    final algorithm = AesGcm.with256bits();
    final secretKey = SecretKey(params.secretKeyBytes);
    final aad = buildAad(params.sourceId, params.chapterUrl);

    final secretBox = await algorithm.encrypt(
      compressedBytes,
      secretKey: secretKey,
      aad: aad,
    );

    return EncryptedChapterEnvelope(
      ciphertext: secretBox.cipherText,
      nonce: secretBox.nonce,
      authTag: secretBox.mac.bytes,
    );
  }

  /// Top-level function executed inside background isolate for decryption.
  static Future<List<String>> _decryptChapterIsolate(
      ChapterDecryptionParams params) async {
    final algorithm = AesGcm.with256bits();
    final secretKey = SecretKey(params.secretKeyBytes);
    final aad = buildAad(params.sourceId, params.chapterUrl);

    final secretBox = SecretBox(
      params.ciphertext,
      nonce: params.nonce,
      mac: Mac(params.authTag),
    );

    final List<int> decryptedCompressedBytes;
    try {
      decryptedCompressedBytes = await algorithm.decrypt(
        secretBox,
        secretKey: secretKey,
        aad: aad,
      );
    } catch (e, st) {
      throw ChapterIntegrityException(
        chapterUrl: params.chapterUrl,
        message:
            'GCM tag verification or decryption failed for ${params.chapterUrl}.',
        cause: e,
        stackTrace: st,
      );
    }

    // Gzip decompression
    final List<int> jsonBytes;
    try {
      jsonBytes = gzip.decode(decryptedCompressedBytes);
    } catch (e, st) {
      throw ChapterIntegrityException(
        chapterUrl: params.chapterUrl,
        message: 'Gzip decompression failed after decryption.',
        cause: e,
        stackTrace: st,
      );
    }

    // UTF-8 JSON decode to paragraphs
    try {
      final jsonStr = utf8.decode(jsonBytes);
      final decoded = jsonDecode(jsonStr);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toList();
      }
      return <String>[];
    } catch (e, st) {
      throw ChapterIntegrityException(
        chapterUrl: params.chapterUrl,
        message: 'Decoded JSON is malformed for ${params.chapterUrl}.',
        cause: e,
        stackTrace: st,
      );
    }
  }
}
