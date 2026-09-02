import 'dart:io';

import 'package:cell_it/core/errors/exceptions.dart';
import 'package:cell_it/core/services/media/ffmpeg_runner.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_config.dart';
import 'package:cell_it/core/services/media/models/video_metadata.dart';
import 'package:video_compress/video_compress.dart';

/// The file the compressor produced plus a description of how.
class CompressionOutcome {
  final String outputPath;
  final bool transcoded;
  final String encoder;
  final String summary;

  const CompressionOutcome({
    required this.outputPath,
    required this.transcoded,
    required this.encoder,
    required this.summary,
  });
}

/// Contract for the compression stage.
abstract class VideoCompressor {
  Future<CompressionOutcome> compress({
    required VideoMetadata source,
    required String outputPath,
    required MediaPipelineConfig config,
    FfmpegProgressCallback? onProgress,
  });
}

/// video_compress package implementation
class PackageVideoCompressor implements VideoCompressor {
  @override
  Future<CompressionOutcome> compress({
    required VideoMetadata source,
    required String outputPath,
    required MediaPipelineConfig config,
    FfmpegProgressCallback? onProgress,
  }) async {
    Subscription? subscription;
    if (onProgress != null) {
      subscription = VideoCompress.compressProgress$.subscribe((progress) {
        onProgress(progress / 100.0);
      });
    }

    try {
      await VideoCompress.setLogLevel(0);
      final mediaInfo = await VideoCompress.compressVideo(
        source.path,
        quality: VideoQuality.MediumQuality,
        deleteOrigin: false,
        includeAudio: config.extractAudio,
      );

      if (mediaInfo == null || mediaInfo.file == null) {
        throw MediaProcessingException('video_compress returned null');
      }

      await mediaInfo.file!.copy(outputPath);

      return CompressionOutcome(
        outputPath: outputPath,
        transcoded: true,
        encoder: 'video_compress',
        summary: 'Compressed using video_compress package',
      );
    } catch (e) {
      throw MediaProcessingException('video_compress failed: $e');
    } finally {
      subscription?.unsubscribe();
    }
  }
}
