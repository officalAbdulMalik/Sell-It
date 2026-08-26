import 'package:equatable/equatable.dart';

import 'video_metadata.dart';

/// A single screenshot lifted out of the video.
class ExtractedFrame extends Equatable {
  final String path;

  /// Position in the source video this frame was captured at.
  final Duration timestamp;

  final int sizeBytes;
  final int width;
  final int height;

  /// 0 is the sharpest frame of the set. Ranking uses encoded JPEG size at a
  /// fixed quality as a blur proxy: blurry frames carry less high-frequency
  /// detail and therefore compress smaller.
  final int sharpnessRank;

  const ExtractedFrame({
    required this.path,
    required this.timestamp,
    required this.sizeBytes,
    required this.width,
    required this.height,
    required this.sharpnessRank,
  });

  ExtractedFrame copyWith({int? sharpnessRank}) => ExtractedFrame(
    path: path,
    timestamp: timestamp,
    sizeBytes: sizeBytes,
    width: width,
    height: height,
    sharpnessRank: sharpnessRank ?? this.sharpnessRank,
  );

  @override
  List<Object?> get props => [
    path,
    timestamp,
    sizeBytes,
    width,
    height,
    sharpnessRank,
  ];
}

/// The audio track pulled out of the video.
class ExtractedAudio extends Equatable {
  final String path;
  final int sizeBytes;
  final String codec;
  final int sampleRate;
  final int channels;
  final Duration duration;

  /// True when the original track was remuxed untouched (no quality loss).
  final bool losslessCopy;

  const ExtractedAudio({
    required this.path,
    required this.sizeBytes,
    required this.codec,
    required this.sampleRate,
    required this.channels,
    required this.duration,
    required this.losslessCopy,
  });

  @override
  List<Object?> get props => [
    path,
    sizeBytes,
    codec,
    sampleRate,
    channels,
    duration,
    losslessCopy,
  ];
}

/// Everything one pipeline run produced. All paths are local files inside
/// [workspacePath]; nothing here has touched the network.
class MediaPipelineResult extends Equatable {
  final VideoMetadata source;
  final VideoMetadata output;

  final String originalVideoPath;
  final String compressedVideoPath;

  /// False when the source was already small enough and was only remuxed.
  final bool transcoded;

  /// Human readable description of what the compressor actually did.
  final String compressionSummary;

  final List<ExtractedFrame> frames;

  final ExtractedAudio? audio;

  /// Why there is no audio, when [audio] is null.
  final String? audioSkippedReason;

  final Duration elapsed;
  final Map<String, Duration> stageTimings;
  final String workspacePath;

  const MediaPipelineResult({
    required this.source,
    required this.output,
    required this.originalVideoPath,
    required this.compressedVideoPath,
    required this.transcoded,
    required this.compressionSummary,
    required this.frames,
    required this.audio,
    required this.audioSkippedReason,
    required this.elapsed,
    required this.stageTimings,
    required this.workspacePath,
  });

  int get bytesSaved => source.sizeBytes - output.sizeBytes;

  double get savedFraction =>
      source.sizeBytes <= 0 ? 0 : bytesSaved / source.sizeBytes;

  /// Frames ordered sharpest first, for a "best shot" picker.
  List<ExtractedFrame> get framesBySharpness =>
      List<ExtractedFrame>.from(frames)
        ..sort((a, b) => a.sharpnessRank.compareTo(b.sharpnessRank));

  @override
  List<Object?> get props => [
    source,
    output,
    originalVideoPath,
    compressedVideoPath,
    transcoded,
    compressionSummary,
    frames,
    audio,
    audioSkippedReason,
    elapsed,
    stageTimings,
    workspacePath,
  ];
}
