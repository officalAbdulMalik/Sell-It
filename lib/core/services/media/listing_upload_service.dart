import 'dart:async';
import 'dart:io';

import 'package:cell_it/core/errors/exceptions.dart';
import 'package:cell_it/features/create_ad/data/models/listing_upload_sign_response.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:http/http.dart' as http;

import 'models/media_pipeline_result.dart';

/// Uploads the on-device pipeline's output straight to storage using the
/// pre-signed PUT URLs from `POST /api/listing/upload/sign`.
///
/// Dart port of the standalone Node.js upload script used to test the sign
/// endpoint: same files, same order (frames, audio, video), just driven from
/// the app instead of pasting a response into a script by hand.
class ListingUploadService {
  /// Uploads every file [sign] has a URL for. Throws
  /// [MediaProcessingException] on the first failed PUT.
  ///
  /// No thumbnail here — the user adds it manually later, when updating the
  /// listing's details, so [sign]'s `thumbnailUrl` is left untouched.
  Future<void> upload({
    required MediaPipelineResult media,
    required ListingUploadSignResponse sign,
  }) async {
    debugPrint(
      '=== LISTING_UPLOAD === ${media.frames.length} frames to upload, '
      '${sign.frameUrls.length} presigned URLs received',
    );

    for (var i = 0; i < media.frames.length; i++) {
      final url = sign.frameUrls['$i'];
      if (url == null || url.isEmpty) {
        debugPrint('=== LISTING_UPLOAD === Frame $i: no presigned URL, skipped');
        continue;
      }
      await _putFile(url, media.frames[i].path, 'image/webp', 'frame $i');
      debugPrint(
        '=== LISTING_UPLOAD === Frame $i uploaded '
        '(key: ${sign.frameKeys.length > i ? sign.frameKeys[i] : "?"})',
      );
    }

    final audioUrl = sign.audioUrl;
    if (audioUrl != null && audioUrl.isNotEmpty && media.audio != null) {
      await _putFile(audioUrl, media.audio!.path, 'audio/mp4', 'audio');
      debugPrint('=== LISTING_UPLOAD === Audio uploaded');
    }

    if (sign.videoUrl.isNotEmpty) {
      await _putFileStreamed(
        sign.videoUrl,
        media.compressedVideoPath,
        'video/mp4',
        'video',
      );
      debugPrint('=== LISTING_UPLOAD === Video uploaded');
    }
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
        'Upload failed for $label ($statusCode)',
        details: body.isEmpty ? null : body,
      );
    }
  }
}
