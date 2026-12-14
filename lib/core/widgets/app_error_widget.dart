import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../network/exceptions.dart';

enum AppErrorType {
  network,
  scraper,
  offline,
  download,
  missingChapter,
  malformedCache,
  database,
  integrity,
  attestation,
  unexpected,
}

class AppErrorDetails {
  final AppErrorType type;
  final String title;
  final String message;
  final IconData icon;

  const AppErrorDetails({
    required this.type,
    required this.title,
    required this.message,
    required this.icon,
  });

  static AppErrorDetails from(Object? error) {
    if (error is DioException) {
      if (error.error is ScrapingUnavailableException) {
        return from(error.error);
      }
      if (error.response?.statusCode == 429) {
        return const AppErrorDetails(
            type: AppErrorType.network,
            title: 'Too Many Requests',
            message: 'Wait a minute and retry.',
            icon: Icons.timer_outlined);
      }
      if (error.type == DioExceptionType.receiveTimeout) {
        return const AppErrorDetails(
            type: AppErrorType.network,
            title: 'Request Timed Out',
            message: 'The response took too long. Try again shortly.',
            icon: Icons.timer_outlined);
      }
    }
    if (error is ChapterIntegrityException) {
      return const AppErrorDetails(
        type: AppErrorType.integrity,
        title: 'Cryptographic Integrity Check Failed',
        message:
            'Encrypted chapter payload or authentication tag is corrupted. For your security, the tampered content cannot be rendered.',
        icon: Icons.gpp_bad_outlined,
      );
    }

    if (error is AppCheckAttestationException) {
      return const AppErrorDetails(
        type: AppErrorType.attestation,
        title: 'App Attestation Verification Failed',
        message:
            'Device verification failed. Use the signed Android release on a device with locked, verified boot.',
        icon: Icons.verified_user_outlined,
      );
    }

    if (error is ScrapingUnavailableException) {
      return const AppErrorDetails(
        type: AppErrorType.scraper,
        title: 'Source Temporarily Unavailable',
        message:
            'This provider could not load the page. Try a different source or retry later.',
        icon: Icons.shield_outlined,
      );
    }

    if (error is LocalChapterNotFoundException) {
      return const AppErrorDetails(
        type: AppErrorType.missingChapter,
        title: 'Chapter Not Downloaded',
        message:
            'This chapter is not available on your device. You can download it for offline reading, open online, or go back.',
        icon: Icons.file_download_off_outlined,
      );
    }

    if (error is MalformedCachedChapterException) {
      return const AppErrorDetails(
        type: AppErrorType.malformedCache,
        title: 'Damaged Chapter File',
        message:
            'The downloaded data for this chapter is damaged and cannot be opened. You can remove it or re-download.',
        icon: Icons.broken_image_outlined,
      );
    }

    if (error is OfflineException) {
      return const AppErrorDetails(
        type: AppErrorType.offline,
        title: 'Offline Mode',
        message:
            'An internet connection is required for this operation. You can still read any downloaded chapters in your library.',
        icon: Icons.wifi_off_outlined,
      );
    }

    if (error is DownloadFailureException) {
      return AppErrorDetails(
        type: AppErrorType.download,
        title: 'Download Incomplete',
        message:
            '${error.message}. Successfully downloaded chapters have been safely preserved.',
        icon: Icons.cloud_download_outlined,
      );
    }

    if (error is DatabaseStorageException) {
      return const AppErrorDetails(
        type: AppErrorType.database,
        title: 'Local Storage Error',
        message:
            'Failed to read or write local database data. Your library data remains safe.',
        icon: Icons.storage_outlined,
      );
    }

    if (error is DioException || error is NetworkApiException) {
      return const AppErrorDetails(
        type: AppErrorType.network,
        title: 'Service Unreachable',
        message:
            'The server could not be reached or returned an unexpected response. Check your network or backend URL.',
        icon: Icons.cloud_off_outlined,
      );
    }

    return const AppErrorDetails(
      type: AppErrorType.unexpected,
      title: 'Unexpected Issue',
      message:
          'An unexpected error occurred. Please try again or go back to continue reading.',
      icon: Icons.error_outline,
    );
  }
}

class AppErrorWidget extends StatelessWidget {
  final Object? error;
  final StackTrace? stackTrace;
  final String? customTitle;
  final String? customMessage;
  final VoidCallback? onRetry;
  final VoidCallback? onGoBack;
  final VoidCallback? onOpenOffline;
  final VoidCallback? onDownloadAgain;
  final VoidCallback? onRemoveCorruptChapter;
  final VoidCallback? onConfigureBackend;
  final bool isInline;

  const AppErrorWidget({
    super.key,
    required this.error,
    this.stackTrace,
    this.customTitle,
    this.customMessage,
    this.onRetry,
    this.onGoBack,
    this.onOpenOffline,
    this.onDownloadAgain,
    this.onRemoveCorruptChapter,
    this.onConfigureBackend,
    this.isInline = false,
  });

  @override
  Widget build(BuildContext context) {
    if (error != null) {
      debugPrint('[AppErrorWidget] Error: $error\nStackTrace: $stackTrace');
    }

    final details = AppErrorDetails.from(error);
    final displayTitle = customTitle ?? details.title;
    final displayMessage = customMessage ?? details.message;

    final content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: isInline ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: isInline ? 48 : 64,
          height: isInline ? 48 : 64,
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF2C2C2C)),
          ),
          child: Icon(
            details.icon,
            size: isInline ? 26 : 34,
            color: const Color(0xFFE57373),
          ),
        ),
        SizedBox(height: isInline ? 10 : 16),
        Text(
          displayTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isInline ? 15 : 17,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Text(
            displayMessage,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isInline ? 12.5 : 13.5,
              color: Colors.white70,
              height: 1.4,
            ),
          ),
        ),
        SizedBox(height: isInline ? 14 : 20),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            if (onRetry != null)
              Semantics(
                button: true,
                label: 'Retry operation',
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(100, 42),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Retry'),
                ),
              ),
            if (onOpenOffline != null)
              Semantics(
                button: true,
                label: 'Open offline chapters',
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(110, 42),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: onOpenOffline,
                  icon: const Icon(Icons.offline_pin, size: 18),
                  label: const Text('Open Offline'),
                ),
              ),
            if (onDownloadAgain != null)
              Semantics(
                button: true,
                label: 'Download chapter again',
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(120, 42),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: onDownloadAgain,
                  icon: const Icon(Icons.download, size: 18),
                  label: const Text('Download Again'),
                ),
              ),
            if (onRemoveCorruptChapter != null)
              Semantics(
                button: true,
                label: 'Remove corrupt chapter file',
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFEF5350),
                    side: const BorderSide(color: Color(0xFFEF5350)),
                    minimumSize: const Size(130, 42),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: onRemoveCorruptChapter,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Remove Chapter'),
                ),
              ),
            if (onConfigureBackend != null)
              Semantics(
                button: true,
                label: 'Configure backend tunnel URL',
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFB39DDB),
                    side: const BorderSide(color: Color(0xFF6C63FF)),
                    minimumSize: const Size(130, 42),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: onConfigureBackend,
                  icon: const Icon(Icons.cloud_sync, size: 18),
                  label: const Text('Configure Backend'),
                ),
              ),
            if (onGoBack != null)
              Semantics(
                button: true,
                label: 'Go back to previous screen',
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white70,
                    minimumSize: const Size(90, 42),
                  ),
                  onPressed: onGoBack,
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: const Text('Go Back'),
                ),
              ),
          ],
        ),
      ],
    );

    if (isInline) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          color: const Color(0xFF121212),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF242424)),
        ),
        child: content,
      );
    }

    return Container(
      color: const Color(0xFF000000), // AMOLED
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      alignment: Alignment.center,
      child: SingleChildScrollView(child: content),
    );
  }
}
