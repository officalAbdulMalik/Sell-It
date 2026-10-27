import 'dart:async';
import 'dart:io';

import 'package:cell_it/core/errors/exceptions.dart';
import 'package:cell_it/features/create_ad/data/models/listing_upload_sign_response.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:http/http.dart' as http;

import 'models/media_pipeline_result.dart';
import 'package:cell_it/core/localization/app_locale.dart';

/// Uploads the on-device pipeline's output straight to storage using the
/// pre-signed PUT URLs from `POST /api/listing/upload/sign`.
///
/// Dart port of the standalone Node.js upload script used to test the sign
/// endpoint: same files, same order (frames, audio, video), just driven from
/// the app instead of pasting a response into a script by hand.
class ListingUploadService {
  /// Uploads every file [sign] has a URL for in parallel. Throws
  /// [MediaProcessingException] on the first failed PUT.
  ///
  /// No thumbnail here — the user adds it manually later, when updating the
  /// listing's details, so [sign]'s `thumbnailUrl` is left untouched.
  ///
  /// [includeVideo] defaults to false: the video currently stays local
  /// through the whole create-ad flow and is uploaded separately later, not
  /// as part of this step — even if [sign] happens to carry a video URL,
  /// it's skipped here unless explicitly asked for.
  Future<void> upload({
    required MediaPipelineResult media,
    required ListingUploadSignResponse sign,
    void Function(double progress, String status)? onProgress,
    bool includeVideo = false,
  }) async {
    debugPrint(
      '=== LISTING_UPLOAD === ${media.frames.length} frames to upload, '
      '${sign.frameUrls.length} presigned URLs received',
    );

    final uploadVideo = includeVideo && sign.videoUrl.isNotEmpty;

    final totalTasks =
        media.frames.length +
        ((sign.audioUrl != null &&
                sign.audioUrl!.isNotEmpty &&
                media.audio != null)
            ? 1
            : 0) +
        (uploadVideo ? 1 : 0);

    var completedTasks = 0;

    void notifyProgress() {
      completedTasks++;
      final progress = totalTasks > 0 ? (completedTasks / totalTasks) : 1.0;
      onProgress?.call(
        progress,
        AppLocale.tr.uploadingMediaPercent((progress * 100).toInt()),
      );
    }

    final futures = <Future<void>>[];

    // 1. Parallel frame uploads
    for (var i = 0; i < media.frames.length; i++) {
      final url = sign.frameUrls['$i'];
      if (url == null || url.isEmpty) {
        debugPrint(
          '=== LISTING_UPLOAD === Frame $i: no presigned URL, skipped',
        );
        continue;
      }
      final framePath = media.frames[i].path;
      final frameIndex = i;
      futures.add(
        _putFile(url, framePath, 'image/webp', 'frame $frameIndex').then((_) {
          debugPrint(
            '=== LISTING_UPLOAD === Frame $frameIndex uploaded '
            '(key: ${sign.frameKeys.length > frameIndex ? sign.frameKeys[frameIndex] : "?"})',
          );
          notifyProgress();
        }),
      );
    }

    // 2. Parallel audio upload
    final audioUrl = sign.audioUrl;
    if (audioUrl != null && audioUrl.isNotEmpty && media.audio != null) {
      futures.add(
        _putFile(audioUrl, media.audio!.path, 'audio/mp4', 'audio').then((_) {
          debugPrint('=== LISTING_UPLOAD === Audio uploaded');
          notifyProgress();
        }),
      );
    }

    // 3. Parallel video upload
    if (uploadVideo) {
      futures.add(
        _putFileStreamed(
          sign.videoUrl,
          media.compressedVideoPath,
          'video/mp4',
          'video',
        ).then((_) {
          debugPrint('=== LISTING_UPLOAD === Video uploaded');
          notifyProgress();
        }),
      );
    }

    // Await all parallel uploads concurrently
    await Future.wait(futures);
    debugPrint(
      '=== LISTING_UPLOAD === All media uploads completed concurrently',
    );
  }

  Future<void> _putFile(
    String url,
    String path,
    String contentType,
    String label,
  ) async {
    final bytes = await File(path).readAsBytes();
    final response = await http.put(
      Uri.parse(url),
      headers: {'Content-Type': contentType},
      body: bytes,
    );
    _checkStatus(response.statusCode, label, response.body);
  }

  /// Streams the file instead of loading it fully into memory — the video is
  /// the one file large enough for that to matter.
  Future<void> _putFileStreamed(
    String url,
    String path,
    String contentType,
    String label,
  ) async {
    final file = File(path);
    final length = await file.length();

    final request = http.StreamedRequest('PUT', Uri.parse(url));
    request.headers['Content-Type'] = contentType;
    request.contentLength = length;

    unawaited(
      file
          .openRead()
          .forEach(request.sink.add)
          .then((_) => request.sink.close())
          .catchError((Object error) {
            request.sink.addError(error);
          }),
    );

    final streamedResponse = await request.send();
    final body = await streamedResponse.stream.bytesToString();
    _checkStatus(streamedResponse.statusCode, label, body);
  }

  void _checkStatus(int statusCode, String label, String body) {
    if (statusCode < 200 || statusCode >= 300) {
      throw MediaProcessingException(
        AppLocale.tr.uploadFailedFor(label, '$statusCode'),
        details: body.isEmpty ? null : body,
      );
    }
  }
}
