class ScrapingUnavailableException implements Exception {
  final String message;
  final dynamic cause;
  final StackTrace? stackTrace;

  const ScrapingUnavailableException(this.message,
      [this.cause, this.stackTrace]);

  @override
  String toString() => 'ScrapingUnavailableException: $message';
}

class NetworkApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic cause;
  final StackTrace? stackTrace;

  const NetworkApiException(this.message,
      {this.statusCode, this.cause, this.stackTrace});

  @override
  String toString() => 'NetworkApiException($statusCode): $message';
}

class OfflineException implements Exception {
  final String message;

  const OfflineException(
      [this.message =
          'This operation requires an active internet connection.']);

  @override
  String toString() => 'OfflineException: $message';
}

class LocalChapterNotFoundException implements Exception {
  final String chapterUrl;
  final String? novelUrl;
  final String? sourceId;
  final String message;

  const LocalChapterNotFoundException({
    required this.chapterUrl,
    this.novelUrl,
    this.sourceId,
    this.message = 'Chapter is not downloaded or available locally.',
  });

  @override
  String toString() => 'LocalChapterNotFoundException($chapterUrl): $message';
}

class MalformedCachedChapterException implements Exception {
  final String chapterUrl;
  final String message;
  final dynamic cause;
  final StackTrace? stackTrace;

  const MalformedCachedChapterException({
    required this.chapterUrl,
    this.message = 'Downloaded chapter content is corrupted or malformed.',
    this.cause,
    this.stackTrace,
  });

  @override
  String toString() => 'MalformedCachedChapterException($chapterUrl): $message';
}

class DownloadFailureException implements Exception {
  final String message;
  final String? chapterUrl;
  final int completedCount;
  final int totalCount;
  final dynamic cause;

  const DownloadFailureException(
    this.message, {
    this.chapterUrl,
    this.completedCount = 0,
    this.totalCount = 0,
    this.cause,
  });

  @override
  String toString() =>
      'DownloadFailureException: $message ($completedCount/$totalCount)';
}

class DatabaseStorageException implements Exception {
  final String message;
  final String operation;
  final dynamic cause;
  final StackTrace? stackTrace;

  const DatabaseStorageException({
    required this.message,
    required this.operation,
    this.cause,
    this.stackTrace,
  });

  @override
  String toString() => 'DatabaseStorageException($operation): $message';
}

class ChapterIntegrityException implements Exception {
  final String chapterUrl;
  final String message;
  final dynamic cause;
  final StackTrace? stackTrace;

  const ChapterIntegrityException({
    required this.chapterUrl,
    this.message = 'Chapter content integrity check failed. Ciphertext or auth tag is corrupted.',
    this.cause,
    this.stackTrace,
  });

  @override
  String toString() => 'ChapterIntegrityException($chapterUrl): $message';
}

class AppCheckAttestationException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic cause;

  const AppCheckAttestationException(
    this.message, {
    this.statusCode,
    this.cause,
  });

  @override
  String toString() =>
      'AppCheckAttestationException($statusCode): $message';
}
