import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web_reader_client/core/network/device_session.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const origin = 'https://reader.example';

  test('signing rejects cleartext and cross-origin requests', () async {
    final session = DeviceSession(origin);
    for (final url in ['http://reader.example', 'https://other.example']) {
      await expectLater(
          session.authorize(RequestOptions(path: url)), throwsStateError);
    }
  });

  test('concurrent requests share a session and get unique signed nonces',
      () async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final signed = <String>[];
    messenger.setMockMethodCallHandler(DeviceSession.channel, (call) async {
      if (call.method == 'identity') return ['leaf', 'root'];
      signed.add(call.arguments['message'] as String);
      return 'signature';
    });
    addTearDown(
        () => messenger.setMockMethodCallHandler(DeviceSession.channel, null));
    final transport = Dio(BaseOptions(baseUrl: origin));
    var calls = 0;
    transport.interceptors
        .add(InterceptorsWrapper(onRequest: (options, handler) {
      calls++;
      handler.resolve(Response(
        requestOptions: options,
        data: options.path == '/auth/challenge'
            ? {'challenge': 'test'}
            : {'token': 'session', 'expires_in': 600},
      ));
    }));
    final session = DeviceSession(origin, transport: transport);
    final requests = List.generate(
        2,
        (_) => RequestOptions(
              path: '/api/test',
              baseUrl: origin,
              method: 'POST',
              data: {'value': 'test'},
            ));
    await Future.wait(requests.map(session.authorize));
    expect(calls, 2);
    expect(signed.first, 'session\ntest');
    expect(signed.toSet(), hasLength(3));
    for (final request in requests) {
      expect(request.headers['Authorization'], 'Bearer session');
      expect(request.headers['X-Signature'], 'signature');
      expect(request.extra['chapterKey'], hasLength(32));
      expect(request.followRedirects, isFalse);
      expect(jsonDecode(request.data as String), {'value': 'test'});
    }
  });
}
