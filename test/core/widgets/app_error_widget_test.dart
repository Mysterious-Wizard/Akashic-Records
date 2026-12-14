import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web_reader_client/core/network/exceptions.dart';
import 'package:web_reader_client/core/widgets/app_error_widget.dart';

void main() {
  test('provider failure and throttle have distinct actions', () {
    final request = RequestOptions(path: '/api/read');
    final source = DioException(
        requestOptions: request,
        error: const ScrapingUnavailableException('failed'));
    final throttle = DioException(
        requestOptions: request,
        response: Response(requestOptions: request, statusCode: 429));
    expect(AppErrorDetails.from(source).type, AppErrorType.scraper);
    expect(AppErrorDetails.from(throttle).title, 'Too Many Requests');
  });

  Widget wrapWidget(Widget child) {
    return MaterialApp(
      theme: ThemeData.dark(),
      home: Scaffold(body: child),
    );
  }

  group('AppErrorWidget Failure State & Recovery Tests', () {
    testWidgets('renders NetworkApiException with Retry and Go Back actions',
        (tester) async {
      bool retried = false;
      bool wentBack = false;

      await tester.pumpWidget(
        wrapWidget(
          AppErrorWidget(
            error: const NetworkApiException('Failed to connect to host:8000',
                statusCode: 502),
            onRetry: () => retried = true,
            onGoBack: () => wentBack = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Service Unreachable'), findsOneWidget);
      expect(
        find.text(
            'The server could not be reached or returned an unexpected response. Check your network or backend URL.'),
        findsOneWidget,
      );

      final retryBtn = find.text('Retry');
      expect(retryBtn, findsOneWidget);
      await tester.tap(retryBtn);
      expect(retried, isTrue);

      final goBackBtn = find.text('Go Back');
      expect(goBackBtn, findsOneWidget);
      await tester.tap(goBackBtn);
      expect(wentBack, isTrue);
    });

    testWidgets(
        'renders ScrapingUnavailableException with Configure Backend action',
        (tester) async {
      bool configured = false;

      await tester.pumpWidget(
        wrapWidget(
          AppErrorWidget(
            error: const ScrapingUnavailableException(
                'Cloudflare challenge blocked source'),
            onConfigureBackend: () => configured = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Source Temporarily Unavailable'), findsOneWidget);
      expect(
        find.text(
            'This provider could not load the page. Try a different source or retry later.'),
        findsOneWidget,
      );

      final configBtn = find.text('Configure Backend');
      expect(configBtn, findsOneWidget);
      await tester.tap(configBtn);
      expect(configured, isTrue);
    });

    testWidgets('renders OfflineException with Open Offline action',
        (tester) async {
      bool openedOffline = false;

      await tester.pumpWidget(
        wrapWidget(
          AppErrorWidget(
            error: const OfflineException('Network unreachable'),
            onOpenOffline: () => openedOffline = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Offline Mode'), findsOneWidget);
      expect(
        find.text(
            'An internet connection is required for this operation. You can still read any downloaded chapters in your library.'),
        findsOneWidget,
      );

      final offlineBtn = find.text('Open Offline');
      expect(offlineBtn, findsOneWidget);
      await tester.tap(offlineBtn);
      expect(openedOffline, isTrue);
    });

    testWidgets(
        'renders LocalChapterNotFoundException with Download Again action',
        (tester) async {
      bool downloadedAgain = false;

      await tester.pumpWidget(
        wrapWidget(
          AppErrorWidget(
            error: const LocalChapterNotFoundException(
                chapterUrl: 'https://novel.com/ch-4'),
            onDownloadAgain: () => downloadedAgain = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chapter Not Downloaded'), findsOneWidget);
      expect(
        find.text(
            'This chapter is not available on your device. You can download it for offline reading, open online, or go back.'),
        findsOneWidget,
      );

      final dlBtn = find.text('Download Again');
      expect(dlBtn, findsOneWidget);
      await tester.tap(dlBtn);
      expect(downloadedAgain, isTrue);
    });

    testWidgets(
        'renders MalformedCachedChapterException with Remove Corrupt Chapter action',
        (tester) async {
      bool removed = false;

      await tester.pumpWidget(
        wrapWidget(
          AppErrorWidget(
            error: const MalformedCachedChapterException(
                chapterUrl: 'https://novel.com/ch-bad'),
            onRemoveCorruptChapter: () => removed = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Damaged Chapter File'), findsOneWidget);
      expect(
        find.text(
            'The downloaded data for this chapter is damaged and cannot be opened. You can remove it or re-download.'),
        findsOneWidget,
      );

      final removeBtn = find.text('Remove Chapter');
      expect(removeBtn, findsOneWidget);
      await tester.tap(removeBtn);
      expect(removed, isTrue);
    });

    testWidgets('renders DatabaseStorageException with Retry action',
        (tester) async {
      bool retried = false;

      await tester.pumpWidget(
        wrapWidget(
          AppErrorWidget(
            error: const DatabaseStorageException(
              message: 'SQLite disk I/O error',
              operation: 'read',
            ),
            onRetry: () => retried = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Local Storage Error'), findsOneWidget);
      expect(
        find.text(
            'Failed to read or write local database data. Your library data remains safe.'),
        findsOneWidget,
      );

      final retryBtn = find.text('Retry');
      expect(retryBtn, findsOneWidget);
      await tester.tap(retryBtn);
      expect(retried, isTrue);
    });

    testWidgets(
        'renders generic unexpected exception safely without raw crash jargon',
        (tester) async {
      await tester.pumpWidget(
        wrapWidget(
          AppErrorWidget(
            error: Exception('Random unhandled runtime crash'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Unexpected Issue'), findsOneWidget);
      expect(
        find.text(
            'An unexpected error occurred. Please try again or go back to continue reading.'),
        findsOneWidget,
      );
    });
  });
}
