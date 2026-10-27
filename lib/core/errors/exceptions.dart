import 'package:cell_it/core/localization/app_locale.dart';

class ServerException implements Exception {
  final String message;
  ServerException(this.message);
}

class CacheException implements Exception {}

/// Thrown when an on-device media processing step (probe, compression,
/// frame extraction or audio extraction) fails.
class MediaProcessingException implements Exception {
  final String message;
  final String? details;

  MediaProcessingException(this.message, {this.details});

  @override
  String toString() =>
      (details == null || details!.isEmpty) ? message : '$message ($details)';
}

/// Thrown when an in-flight media processing job is cancelled by the user.
class MediaProcessingCancelledException implements Exception {
  const MediaProcessingCancelledException();

  @override
  String toString() => AppLocale.tr.mediaProcessingCancelled;
}
