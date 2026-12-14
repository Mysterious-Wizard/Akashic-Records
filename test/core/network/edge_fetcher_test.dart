import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web_reader_client/core/network/edge_fetcher.dart';

class MockHeadlessRunner implements HeadlessRunner {
  bool called = false;
  String returnedHtml =
      '<html><body><p>Rendered from headless</p></body></html>';

  @override
  Future<String> fetchHtml(String url) async {
    called = true;
    return returnedHtml;
  }
}

void main() {
  group('EdgeFetcher & Cloudflare Detection Tests', () {
    test('isCloudflareChallenge accurately detects challenges', () {
      expect(isCloudflareChallenge(503, '<html>Error</html>'), isTrue);
      expect(isCloudflareChallenge(403, '<html>Forbidden</html>'), isTrue);
      expect(
        isCloudflareChallenge(
          200,
          '<html><head><title>Just a moment...</title></head><body>Verify you are human</body></html>',
        ),
        isTrue,
      );
      expect(
        isCloudflareChallenge(
          200,
          '<html><body><script src="https://challenges.cloudflare.com/turnstile/v0/api.js"></script></body></html>',
        ),
        isTrue,
      );
      expect(
        isCloudflareChallenge(
          200,
          '<html><body><h1>Chapter 1</h1><p>Normal novel text here.</p></body></html>',
        ),
        isFalse,
      );
    });

    test('Tier 1 returns direct HTML if response is 200 without challenge',
        () async {
      final dio = Dio();
      dio.httpClientAdapter = _MockHttpClientAdapter((options) async {
        return ResponseBody.fromString(
          '<html><body><h1>Direct Chapter</h1><p>Clean text</p></body></html>',
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final mockHeadless = MockHeadlessRunner();
      final edgeFetcher = DefaultEdgeFetcher(
        dio: dio,
        headlessRunner: mockHeadless,
      );

      final result = await edgeFetcher.fetchHtml('https://novelfire.net/ch-1');

      expect(result, contains('Direct Chapter'));
      expect(mockHeadless.called, isFalse); // Tier 2 should NOT be called
    });

    test(
        'Falls back to Tier 2 (HeadlessRunner) when Tier 1 encounters Cloudflare challenge',
        () async {
      final dio = Dio();
      dio.httpClientAdapter = _MockHttpClientAdapter((options) async {
        return ResponseBody.fromString(
          '<html><title>Just a moment...</title><body>Checking your browser before accessing</body></html>',
          200,
        );
      });

      final mockHeadless = MockHeadlessRunner();
      final edgeFetcher = DefaultEdgeFetcher(
        dio: dio,
        headlessRunner: mockHeadless,
      );

      final result = await edgeFetcher.fetchHtml('https://novelfire.net/ch-1');

      expect(result, contains('Rendered from headless'));
      expect(mockHeadless.called, isTrue); // Tier 2 MUST be called
    });

    test('Falls back to Tier 2 when Tier 1 HTTP request throws 403 or 503',
        () async {
      final dio = Dio();
      dio.httpClientAdapter = _MockHttpClientAdapter((options) async {
        return ResponseBody.fromString(
          'Cloudflare error 403',
          403,
        );
      });

      final mockHeadless = MockHeadlessRunner();
      final edgeFetcher = DefaultEdgeFetcher(
        dio: dio,
        headlessRunner: mockHeadless,
      );

      final result = await edgeFetcher.fetchHtml('https://novelfire.net/ch-1');

      expect(result, contains('Rendered from headless'));
      expect(mockHeadless.called, isTrue);
    });
  });
}

class _MockHttpClientAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) _handler;

  _MockHttpClientAdapter(this._handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}
