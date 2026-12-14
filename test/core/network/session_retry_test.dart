import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web_reader_client/core/network/device_session.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const origin = 'https://reader.example';

  for (final status in [401, 403]) {
    test('session retry limited for $status', () async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
          DeviceSession.channel,
          (call) async =>
              call.method == 'identity' ? ['leaf', 'root'] : 'signature');
      addTearDown(() =>
          messenger.setMockMethodCallHandler(DeviceSession.channel, null));
      final auth = Dio(BaseOptions(baseUrl: origin));
      var sessions = 0;
      auth.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
        handler.resolve(Response(
            requestOptions: options,
            data: options.path == '/auth/challenge'
                ? {'challenge': 'test'}
                : {'token': 'token${++sessions}', 'expires_in': 600}));
      }));
      final dio = Dio(BaseOptions(baseUrl: origin));
      dio.interceptors
          .add(DeviceSession(origin, transport: auth).interceptor(dio));
      final seen = <String>[];
      dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
        expect(options.headers.containsKey('X-Gateway-Token'), isFalse);
        seen.add(options.headers['Authorization'] as String);
        handler.reject(
            DioException(
                requestOptions: options,
                response:
                    Response(requestOptions: options, statusCode: status)),
            true);
      }));
      await expectLater(dio.get('/api/sources'), throwsA(isA<DioException>()));
      expect(
          seen,
          status == 401
              ? ['Bearer token1', 'Bearer token2']
              : ['Bearer token1']);
    });
  }
}
