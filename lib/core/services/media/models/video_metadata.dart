import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// Immutable description of a media file, produced by `VideoProbe`.
///
/// Every decision the pipeline makes (skip or transcode, target resolution,
/// frame timestamps, progress percentage) is derived from this object, which
/// is why probing is the first stage and never skipped.
class VideoMetadata extends Equatable {
  final String path;
  final int sizeBytes;
  final int durationMs;

  /// Dimensions as stored in the container, *before* rotation is applied.
  final int storedWidth;
  final int storedHeight;

  /// 0, 90, 180 or 270. Phone cameras store the orientation as metadata
  /// instead of rotating the pixels, so this must be honoured when the
  /// scale target is computed, otherwise portrait clips come out sideways.
  final int rotationDegrees;

  final String videoCodec;
  final double frameRate;

  /// Transfer characteristics as reported by FFprobe, e.g. `bt709` for SDR or
  /// `smpte2084` / `arib-std-b67` for HDR.
  final String? colorTransfer;

  /// Colour primaries, e.g. `bt709` or `bt2020`.
  final String? colorPrimaries;

  /// Source pixel format, e.g. `yuv420p` or `yuv420p10le`.
  final String? pixelFormat;

  /// Overall container bitrate in bits per second.
  final int bitrate;

  final String? audioCodec;
  final int? audioSampleRate;
  final int? audioChannels;

  const VideoMetadata({
    required this.path,
    required this.sizeBytes,
    required this.durationMs,
    required this.storedWidth,
    required this.storedHeight,
    required this.rotationDegrees,
    required this.videoCodec,
    required this.frameRate,
    required this.bitrate,
    this.colorTransfer,
    this.colorPrimaries,
    this.pixelFormat,
    this.audioCodec,
    this.audioSampleRate,
    this.audioChannels,
  });

  bool get hasAudio => audioCodec != null;

  /// True for HDR footage (iPhone "HDR video" / Dolby Vision, and most
  /// flagship Android camera modes).
  ///
  /// This matters because squashing HDR straight into 8-bit SDR without
  /// tone mapping is what makes a re-encode look washed out and dark even
  /// when the bitrate is generous.
  bool get isHdr {
    final transfer = colorTransfer?.toLowerCase();
    return transfer == 'smpte2084' ||
        transfer == 'arib-std-b67' ||
        transfer == 'smpte428' ||
        (colorPrimaries?.toLowerCase() == 'bt2020' &&
            (pixelFormat?.contains('10') ?? false));
  }

  bool get isQuarterTurned => rotationDegrees == 90 || rotationDegrees == 270;

  /// Width as the viewer sees it, i.e. after rotation metadata is applied.
  int get displayWidth => isQuarterTurned ? storedHeight : storedWidth;

  /// Height as the viewer sees it, i.e. after rotation metadata is applied.
  int get displayHeight => isQuarterTurned ? storedWidth : storedHeight;

  int get longestSide => math.max(displayWidth, displayHeight);

  Duration get duration => Duration(milliseconds: durationMs);

  String get resolutionLabel => '${displayWidth}x$displayHeight';

  @override
  List<Object?> get props => [
    path,
    sizeBytes,
    durationMs,
    storedWidth,
    storedHeight,
    rotationDegrees,
    videoCodec,
    frameRate,
    bitrate,
    colorTransfer,
    colorPrimaries,
    pixelFormat,
    audioCodec,
    audioSampleRate,
    audioChannels,
  ];
}
