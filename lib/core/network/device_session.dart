import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

String _sha256(String text) => Sha256()
    .toSync()
    .hashSync(utf8.encode(text))
    .bytes
    .map((b) => b.toRadixString(16).padLeft(2, '0'))
    .join();

class DeviceSession {
  static const channel = MethodChannel('akashic.records/keys');
  final Dio auth;
  final String origin;
  final _random = Random.secure();
  String? _token;
  DateTime _expiry = DateTime.fromMillisecondsSinceEpoch(0);
  Future<String>? _pending;

  DeviceSession(String baseUrl, {Dio? transport})
      : origin = baseUrl,
        auth = transport ??
            Dio(BaseOptions(
              baseUrl: baseUrl,
              followRedirects: false,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 60),
            ));

  Future<String> _sign(String message) async {
    final signature = await channel.invokeMethod<String>('sign', {
      'origin': _sha256(origin),
      'message': message,
    });
    return signature!;
  }

  Future<String> _open({bool reenroll = false}) async {
    final response = await auth.post('/auth/challenge');
    final challenge = response.data['challenge'] as String;
    final chain = await channel.invokeListMethod<String>('identity', {
      'origin': _sha256(origin),
      'challenge': challenge,
      'reenroll': reenroll,
    });
    final Response session;
    try {
      session = await auth.post('/auth/session', data: {
        'challenge': challenge,
        'chain': chain,
        'signature': await _sign('session\n$challenge'),
      });
    } on DioException catch (error) {
      if (!reenroll && error.response?.statusCode == 409) {
        return _open(reenroll: true);
      }
      rethrow;
    }
    final token = session.data['token'] as String;
    _expiry = DateTime.now()
        .add(Duration(seconds: session.data['expires_in'] as int))
        .subtract(const Duration(seconds: 30));
    _token = token;
    return token;
  }

  Future<void> authorize(RequestOptions options) async {
    final uri = options.uri;
    if (uri.scheme != 'https' ||
        uri.origin != origin ||
        uri.userInfo.isNotEmpty) {
      throw StateError('Use the HTTPS origin of your Akashic server.');
    }
    final token = _token != null && DateTime.now().isBefore(_expiry)
        ? _token!
        : await (_pending ??= _open().whenComplete(() => _pending = null));
    final nonce = List.generate(
            16, (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'))
        .join();
    final target = uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
    if (options.data != null && options.data is! String) {
      options.data = jsonEncode(options.data);
      options.contentType = Headers.jsonContentType;
    }
    final digest = _sha256(options.data as String? ?? '');
    final signature = await _sign(
        ['request', token, nonce, options.method, target, digest].join('\n'));
    options.followRedirects = false;
    options.headers.addAll({
      'Authorization': 'Bearer $token',
      'X-Nonce': nonce,
      'X-Signature': signature,
    });
    options.extra['chapterKey'] =
        Sha256().toSync().hashSync(utf8.encode('chapter:$token')).bytes;
  }

  Interceptor interceptor(Dio dio) => InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            await authorize(options);
            handler.next(options);
          } catch (error) {
            handler.reject(DioException(
                requestOptions: options,
                error: error,
                message:
                    'Device verification failed. Check the server and device.'));
          }
        },
        onError: (error, handler) async {
          final options = error.requestOptions;
          if (error.response?.statusCode != 401 ||
              options.extra['renewed'] == true) {
            return handler.next(error);
          }
          if (options.headers['Authorization'] == 'Bearer $_token') {
            _token = null;
          }
          options.extra['renewed'] = true;
          try {
            handler.resolve(await dio.fetch(options));
          } on DioException catch (retryError) {
            handler.reject(retryError);
          }
        },
      );
}
