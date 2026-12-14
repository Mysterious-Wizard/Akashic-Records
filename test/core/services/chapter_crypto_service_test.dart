import 'package:flutter_test/flutter_test.dart';
import 'package:web_reader_client/core/network/exceptions.dart';
import 'package:web_reader_client/core/services/chapter_crypto_service.dart';

void main() {
  group('ChapterCryptoService Background Isolate & AES-256-GCM Tests', () {
    late ChapterCryptoService cryptoService;

    setUp(() {
      cryptoService = ChapterCryptoService(masterKeyBytes: List.generate(32, (i) => i));
    });

    test('AAD is correctly formatted as UTF-8 bytes of \${source_id}:\${chapter_url}', () {
      final aadBytes = ChapterCryptoService.buildAad('novelfull', 'https://novelfull.com/ch-1');
      expect(String.fromCharCodes(aadBytes), equals('novelfull:https://novelfull.com/ch-1'));
    });

    test('encrypt and decrypt roundtrip in background isolate yields identical paragraphs', () async {
      final paragraphs = [
        'Prologue: The Awakening',
        'A cold gust of wind swept across the ancient ruins.',
        'Paragraph three contains UTF-8 characters: 剑道独尊 and emojis: ⚡🔥.',
      ];

      final envelope = await cryptoService.encryptChapter(
        paragraphs: paragraphs,
        sourceId: 'novelfull',
        chapterUrl: 'https://novelfull.com/ch-1',
      );

      expect(envelope.ciphertext.isNotEmpty, isTrue);
      expect(envelope.nonce.isNotEmpty, isTrue);
      expect(envelope.authTag.length, equals(16)); // Standard 16-byte GCM tag

      final decrypted = await cryptoService.decryptChapter(
        ciphertext: envelope.ciphertext,
        nonce: envelope.nonce,
        authTag: envelope.authTag,
        sourceId: 'novelfull',
        chapterUrl: 'https://novelfull.com/ch-1',
      );

      expect(decrypted, equals(paragraphs));
    });

    test('tampered ciphertext throws ChapterIntegrityException', () async {
      final paragraphs = ['Secret text line'];
      final envelope = await cryptoService.encryptChapter(
        paragraphs: paragraphs,
        sourceId: 'novelfull',
        chapterUrl: 'https://novelfull.com/ch-1',
      );

      // Mutate ciphertext
      final tamperedCiphertext = List<int>.from(envelope.ciphertext);
      tamperedCiphertext[0] ^= 0xFF;

      expect(
        () => cryptoService.decryptChapter(
          ciphertext: tamperedCiphertext,
          nonce: envelope.nonce,
          authTag: envelope.authTag,
          sourceId: 'novelfull',
          chapterUrl: 'https://novelfull.com/ch-1',
        ),
        throwsA(isA<ChapterIntegrityException>()),
      );
    });

    test('modified auth tag throws ChapterIntegrityException', () async {
      final paragraphs = ['Secret text line'];
      final envelope = await cryptoService.encryptChapter(
        paragraphs: paragraphs,
        sourceId: 'novelfull',
        chapterUrl: 'https://novelfull.com/ch-1',
      );

      // Mutate auth tag
      final tamperedTag = List<int>.from(envelope.authTag);
      tamperedTag[0] ^= 0x01;

      expect(
        () => cryptoService.decryptChapter(
          ciphertext: envelope.ciphertext,
          nonce: envelope.nonce,
          authTag: tamperedTag,
          sourceId: 'novelfull',
          chapterUrl: 'https://novelfull.com/ch-1',
        ),
        throwsA(isA<ChapterIntegrityException>()),
      );
    });

    test('mismatched AAD (different chapterUrl or sourceId) throws ChapterIntegrityException', () async {
      final paragraphs = ['Secret text line'];
      final envelope = await cryptoService.encryptChapter(
        paragraphs: paragraphs,
        sourceId: 'novelfull',
        chapterUrl: 'https://novelfull.com/ch-1',
      );

      // Decrypt with different chapterUrl
      expect(
        () => cryptoService.decryptChapter(
          ciphertext: envelope.ciphertext,
          nonce: envelope.nonce,
          authTag: envelope.authTag,
          sourceId: 'novelfull',
          chapterUrl: 'https://novelfull.com/ch-2',
        ),
        throwsA(isA<ChapterIntegrityException>()),
      );

      // Decrypt with different sourceId
      expect(
        () => cryptoService.decryptChapter(
          ciphertext: envelope.ciphertext,
          nonce: envelope.nonce,
          authTag: envelope.authTag,
          sourceId: 'royalroad',
          chapterUrl: 'https://novelfull.com/ch-1',
        ),
        throwsA(isA<ChapterIntegrityException>()),
      );
    });

    test('wrong secret key throws ChapterIntegrityException', () async {
      final paragraphs = ['Secret text line'];
      final envelope = await cryptoService.encryptChapter(
        paragraphs: paragraphs,
        sourceId: 'novelfull',
        chapterUrl: 'https://novelfull.com/ch-1',
      );

      final wrongKey = List<int>.filled(32, 0xFF);

      expect(
        () => cryptoService.decryptChapter(
          ciphertext: envelope.ciphertext,
          nonce: envelope.nonce,
          authTag: envelope.authTag,
          sourceId: 'novelfull',
          chapterUrl: 'https://novelfull.com/ch-1',
          keyOverride: wrongKey,
        ),
        throwsA(isA<ChapterIntegrityException>()),
      );
    });
  });
}
