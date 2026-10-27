import 'dart:io';
import 'dart:math' as math;

import 'package:cell_it/core/errors/exceptions.dart';
import 'package:cell_it/core/services/media/ffmpeg_runner.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_config.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_result.dart';
import 'package:cell_it/core/services/media/models/video_metadata.dart';
import 'package:path/path.dart' as p;
import 'package:cell_it/core/localization/app_locale.dart';

/// Lifts evenly spaced, full quality screenshots out of a video.
///
/// The previous implementation ran `-vf fps=1 -vframes 6`, which only ever
/// looked at the first six seconds of the clip. Here each frame is seeked to
/// an explicit timestamp instead, so the set always spans the whole video and
/// never repeats.
class FrameExtractor {
  final FfmpegRunner _runner;

  FrameExtractor(this._runner);

  /// Timestamps used for [count] frames of a [durationMs] long video.
  ///
  /// The video is split into [count] equal slices (`duration / count`) and
  /// frame `i` (1-indexed) is taken at the end of its slice — e.g. an 8 s
  /// video with 8 frames gets one frame per second (1s, 2s, ... 8s). The very
  /// last timestamp is pulled back slightly so it never seeks to (or past)
  /// the exact end of the file, which some sources fail to decode a frame at.
  static List<Duration> timestampsFor({
    required int durationMs,
    required int count,
  }) {
    final safeCount = math.max(1, count);
    final interval = durationMs / safeCount;
    return List<Duration>.generate(safeCount, (index) {
      var position = interval * (index + 1);
      if (position >= durationMs) position = durationMs - 50;
      if (position < 0) position = 0;
      return Duration(milliseconds: position.round());
    });
  }

  Future<List<ExtractedFrame>> extract({
    required VideoMetadata source,
    required String sourcePath,
    required Directory outputDirectory,
    required MediaPipelineConfig config,
    void Function(double fraction)? onProgress,
  }) async {
    // A clip shorter than half a second has one usable frame, not eight.
    final count = source.durationMs < 400 ? 1 : math.max(1, config.frameCount);
    final timestamps = timestampsFor(
      durationMs: source.durationMs,
      count: count,
    );

    final frames = <ExtractedFrame>[];

    for (var index = 0; index < timestamps.length; index++) {
      _runner.ensureActive();

      final timestamp = timestamps[index];
      final path = p.join(
        outputDirectory.path,
        'frame_${(index + 1).toString().padLeft(2, '0')}.webp',
      );

      await _runner.run(
        _argumentsFor(
          sourcePath: sourcePath,
          timestamp: timestamp,
          outputPath: path,
          quality: config.frameWebpQuality,
        ),
      );

      final file = File(path);
      if (await file.exists()) {
        final length = await file.length();
        if (length > 0) {
          frames.add(
            ExtractedFrame(
              path: path,
              timestamp: timestamp,
              sizeBytes: length,
              width: source.displayWidth,
              height: source.displayHeight,
              sharpnessRank: 0,
            ),
          );
        }
      }

      onProgress?.call((index + 1) / timestamps.length);
    }

    if (frames.isEmpty) {
      throw MediaProcessingException(AppLocale.tr.noFramesCaptured);
    }

    return _rankBySharpness(frames);
  }

  /// Ranks frames sharpest first.
  ///
  /// Every frame is encoded at the same WebP quality from the same source, so
  /// the encoded size is a reliable stand-in for how much high-frequency
  /// detail the frame holds: a blurred or motion-smeared frame compresses
  /// smaller. That gives a good default thumbnail without decoding pixels
  /// back into Dart.
  List<ExtractedFrame> _rankBySharpness(List<ExtractedFrame> frames) {
    final byDetail = List<ExtractedFrame>.from(frames)
      ..sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));

    final ranks = <String, int>{};
    for (var index = 0; index < byDetail.length; index++) {
      ranks[byDetail[index].path] = index;
    }

    return frames
        .map((frame) => frame.copyWith(sharpnessRank: ranks[frame.path] ?? 0))
        .toList();
  }

  List<String> _argumentsFor({
    required String sourcePath,
    required Duration timestamp,
    required String outputPath,
    required int quality,
  }) {
    final seconds = (timestamp.inMilliseconds / 1000).toStringAsFixed(3);
    return <String>[
      '-hide_banner',
      '-y',
      // Seeking before -i is input seeking: FFmpeg jumps straight to the
      // position instead of decoding the file from the start.
      '-ss', seconds,
      '-i', sourcePath,
      '-frames:v', '1',
      '-c:v', 'libwebp',
      '-lossless', '0',
      '-quality', '$quality',
      '-an',
      // image2 needs to be told it is overwriting a single fixed filename.
      '-update', '1',
      outputPath,
    ];
  }
}
