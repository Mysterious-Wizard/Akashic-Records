import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'exceptions.dart';

abstract class EdgeFetcher {
  Future<String> fetchHtml(String url);
}

abstract class HeadlessRunner {
  Future<String> fetchHtml(String url);
}

/// Detects if HTML or HTTP status indicates Cloudflare anti-bot challenge
bool isCloudflareChallenge(int? statusCode, String html) {
  if (statusCode == 403 || statusCode == 503) {
    return true;
  }
  final lower = html.toLowerCase();
  if (lower.contains('challenges.cloudflare.com') ||
      lower.contains('cf-browser-verification') ||
      lower.contains('cf_chl_opt') ||
      lower.contains('just a moment...') ||
      lower.contains('checking your browser before accessing') ||
      lower.contains('attention required! | cloudflare') ||
      lower.contains('turnstile')) {
    return true;
  }
  return false;
}

class DefaultHeadlessRunner implements HeadlessRunner {
  @override
  Future<String> fetchHtml(String url) async {
    final completer = Completer<String>();
    HeadlessInAppWebView? headlessWebView;

    try {
      headlessWebView = HeadlessInAppWebView(
        initialUrlRequest: URLRequest(url: WebUri(url)),
        initialSettings: InAppWebViewSettings(
          userAgent:
              'Mozilla/5.0 (Linux; Android 14; Pixel 8 Build/UQ1A.240205.004) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.6367.82 Mobile Safari/537.36',
          javaScriptEnabled: true,
          isInspectable: false,
          transparentBackground: true,
        ),
        onLoadStop: (controller, uri) async {
          try {
            final html = await controller.evaluateJavascript(
              source: 'document.documentElement.outerHTML;',
            );
            if (html != null && html is String && html.isNotEmpty) {
              if (!isCloudflareChallenge(null, html) &&
                  !completer.isCompleted) {
                completer.complete(html);
              }
            }
          } catch (e) {
            if (!completer.isCompleted) {
              completer.completeError(e);
            }
          }
        },
        onReceivedError: (controller, request, error) {
          // Images, scripts and frames can fail independently of the document.
          if (request.isForMainFrame != true) return;
          if (!completer.isCompleted) {
            completer.completeError(
              ScrapingUnavailableException(
                'HeadlessInAppWebView failed for $url: ${error.description}',
              ),
            );
          }
        },
      );

      await headlessWebView.run();

      return await completer.future.timeout(
        const Duration(seconds: 25),
        onTimeout: () => throw ScrapingUnavailableException(
          'HeadlessInAppWebView timed out fetching $url',
        ),
      );
    } finally {
      await headlessWebView?.dispose();
    }
  }
}

class DefaultEdgeFetcher implements EdgeFetcher {
  final Dio _dio;
  final HeadlessRunner _headlessRunner;

  DefaultEdgeFetcher({
    Dio? dio,
    HeadlessRunner? headlessRunner,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 30),
                responseType: ResponseType.plain,
                headers: {
                  'User-Agent':
                      'Mozilla/5.0 (Linux; Android 14; Pixel 8 Build/UQ1A.240205.004) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.6367.82 Mobile Safari/537.36',
                  'Accept':
                      'text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8',
                  'Accept-Language': 'en-US,en;q=0.9',
                  'Sec-Ch-Ua':
                      '"Chromium";v="124", "Google Chrome";v="124", "Not-A.Brand";v="99"',
                  'Sec-Ch-Ua-Mobile': '?1',
                  'Sec-Ch-Ua-Platform': '"Android"',
                },
              ),
            ),
        _headlessRunner = headlessRunner ?? DefaultHeadlessRunner();

  @override
  Future<String> fetchHtml(String url) async {
    // Tier 1: Fast direct HTTP fetch on device residential/cellular IP
    try {
      final response = await _dio.get<String>(url);
      final rawHtml = response.data ?? '';

      if (response.statusCode == 200 &&
          rawHtml.isNotEmpty &&
          !isCloudflareChallenge(response.statusCode, rawHtml)) {
        return rawHtml;
      }
    } on DioException catch (e) {
      final respData = e.response?.data?.toString() ?? '';
      if (!isCloudflareChallenge(e.response?.statusCode, respData)) {
        rethrow;
      }
    } catch (_) {
      // Fall through to Tier 2
    }

    // Tier 2: Headless InAppWebView with full DOM resolution & JS execution
    return await _headlessRunner.fetchHtml(url);
  }
}
