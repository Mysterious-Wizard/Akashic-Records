import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'device_session.dart';

import 'base_url_provider.dart';
import 'edge_fetcher.dart';
import 'inverse_proxy_interceptor.dart';

/// Provider for edge fetcher (can be overridden in tests).
final edgeFetcherProvider = Provider<EdgeFetcher>((ref) {
  return DefaultEdgeFetcher();
});

/// JSON Logging Interceptor for network requests and responses
class JsonLoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      final logData = {
        'event': 'network_request',
        'method': options.method,
        'path': options.path,
        'baseUrl': options.baseUrl,
      };
      debugPrint('[API REQUEST] ${jsonEncode(logData)}');
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      final logData = {
        'event': 'network_response',
        'statusCode': response.statusCode,
        'path': response.requestOptions.path,
      };
      debugPrint('[API RESPONSE] ${jsonEncode(logData)}');
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      final logData = {
        'event': 'network_error',
        'statusCode': err.response?.statusCode,
        'path': err.requestOptions.path,
        'message': err.message,
      };
      debugPrint('[API ERROR] ${jsonEncode(logData)}');
    }
    handler.next(err);
  }
}

Dio createIngestDio({required String baseUrl, DeviceSession? session}) {
  final dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    followRedirects: false,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 60),
    sendTimeout: const Duration(seconds: 15),
    headers: {'Accept': 'application/json'},
  ));
  dio.interceptors.add((session ?? DeviceSession(baseUrl)).interceptor(dio));
  return dio;
}

Dio createDioClient({
  required String baseUrl,
  required EdgeFetcher edgeFetcher,
  DeviceSession? session,
  Dio? ingestDio,
  bool enableLogging = true,
}) {
  final device = session ?? DeviceSession(baseUrl);
  final dio = createIngestDio(baseUrl: baseUrl, session: device);
  final ingest =
      ingestDio ?? createIngestDio(baseUrl: baseUrl, session: device);
  dio.interceptors.add(InverseProxyInterceptor(
    edgeFetcher: edgeFetcher,
    ingestDioProvider: () => ingest,
  ));
  if (enableLogging) dio.interceptors.add(JsonLoggingInterceptor());
  return dio;
}

final dioProvider = Provider<Dio>((ref) => createDioClient(
      baseUrl: ref.watch(baseUrlProvider),
      edgeFetcher: ref.watch(edgeFetcherProvider),
    ));
