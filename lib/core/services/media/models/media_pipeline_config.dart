import 'package:equatable/equatable.dart';

/// Which H.264 encoder the compressor should ask FFmpeg for.
enum VideoEncoderPreference {
  /// Hardware where it exists (VideoToolbox on iOS/macOS), x264 elsewhere.
  auto,

  /// Force the platform hardware encoder. Falls back to x264 if it fails,
  /// which is what happens on the iOS Simulator.
  hardware,

  /// Force libx264. Encodes at a constant quality (CRF) instead of a fixed
  /// bitrate, which is the only way to guarantee the output looks like the
  /// source regardless of how busy the footage is. This is the default.
  software,
}

/// How the audio track is lifted out of the video.
enum AudioExtractionMode {
  /// Remux the original track untouched when it is already AAC. Instant and
  /// bit-exact; re-encodes only when the source codec is something else.
  copy,

  /// 16 kHz mono, the shape speech-to-text engines expect. Much smaller.
  speech,
}

/// Tuning for a single pipeline run.
///
/// The defaults are deliberately quality-first: keep the native resolution up
/// to 1080p, encode at a constant *quality* rather than a fixed bitrate, and
/// leave the audio track untouched. A typical phone recording lands at roughly
/// half its original size with no visible difference on a phone screen —
/// shrinking it further is what starts to show as mush in fabric, hair and
/// text, which is exactly what a marketplace listing must not lose.
class MediaPipelineConfig extends Equatable {
  /// Longest side of the compressed video. 1920 keeps 1080p footage at its
  /// native resolution and only downscales 4K.
  final int maxLongSide;

  /// x264 constant rate factor: the quality dial. Lower is better and bigger.
  /// 18 is visually lossless, 20 is transparent on a phone screen, 23 starts
  /// to be visible on detailed textures.
  final int crf;

  /// x264 speed/efficiency trade-off. At a fixed CRF the *quality* is the
  /// same across presets; a faster preset simply spends more bits to get
  /// there. `veryfast` keeps the wizard responsive on mid-range Android.
  final String x264Preset;

  /// Frames above this are resampled down. Left at 60 so normal 60 fps
  /// recordings keep their motion; only slow-motion sources are clamped.
  final int maxFrameRate;

  /// Bitrate used when the hardware encoder is selected, because VideoToolbox
  /// has no CRF mode. This is the value for a 1280x720 output; the compressor
  /// scales it by the real pixel count, so 1080p gets ~13.5 Mbps.
  final int hardwareBaseBitrate;

  final int audioBitrateKbps;

  /// Fraction of the source bitrate the output is allowed to use as a
  /// ceiling. CRF alone is an absolute quality target with no idea how big
  /// the input was, so a lightly compressed source can come back barely
  /// smaller. This cap ties the result to the input: roughly half the bits,
  /// with CRF still free to spend fewer on easy footage.
  final double bitrateCapFraction;

  /// Floor and ceiling for that cap, so a tiny source is not starved and a
  /// 50 Mbps 4K source is not handed an absurd budget.
  final int minBitrateCap;
  final int maxBitrateCap;

  /// A video already at or below this bitrate *and* within [maxLongSide] is
  /// remuxed rather than re-encoded: transcoding it again would only throw
  /// away quality for a handful of megabytes.
  final int passthroughMaxBitrate;

  /// How many screenshots to lift out of the video.
  final int frameCount;

  /// FFmpeg `-quality` for the WebP frames, 0-100. 80 is a strong quality
  /// vs. size trade-off — visually clean while noticeably smaller than an
  /// equivalent-quality JPEG, which is what makes uploading them fast.
  final int frameWebpQuality;

  /// Take the screenshots from the untouched original instead of the
  /// compressed copy. Slightly slower, visibly sharper.
  final bool framesFromOriginal;

  final bool extractAudio;

  /// Tone map HDR sources into SDR instead of clipping them. Without this an
  /// iPhone HDR clip re-encodes to something noticeably dark and desaturated.
  final bool tonemapHdr;

  final VideoEncoderPreference encoderPreference;

  final AudioExtractionMode audioMode;

  const MediaPipelineConfig({
    this.maxLongSide = 1920,
    this.crf = 20,
    this.x264Preset = 'fast',
    this.maxFrameRate = 60,
    this.hardwareBaseBitrate = 8000000,
    this.audioBitrateKbps = 160,
    this.bitrateCapFraction = 1.0,
    this.minBitrateCap = 1500000,
    this.maxBitrateCap = 16000000,
    this.passthroughMaxBitrate = 4000000,
    this.frameCount = 8,
    this.frameWebpQuality = 80,
    this.framesFromOriginal = true,
    this.extractAudio = true,
    this.tonemapHdr = true,
    this.encoderPreference = VideoEncoderPreference.software,
    this.audioMode = AudioExtractionMode.copy,
  });

  MediaPipelineConfig copyWith({
    int? maxLongSide,
    int? crf,
    String? x264Preset,
    int? maxFrameRate,
    int? hardwareBaseBitrate,
    int? audioBitrateKbps,
    double? bitrateCapFraction,
    int? minBitrateCap,
    int? maxBitrateCap,
    int? passthroughMaxBitrate,
    int? frameCount,
    int? frameWebpQuality,
    bool? framesFromOriginal,
    bool? extractAudio,
    bool? tonemapHdr,
    VideoEncoderPreference? encoderPreference,
    AudioExtractionMode? audioMode,
  }) {
    return MediaPipelineConfig(
      maxLongSide: maxLongSide ?? this.maxLongSide,
      crf: crf ?? this.crf,
      x264Preset: x264Preset ?? this.x264Preset,
      maxFrameRate: maxFrameRate ?? this.maxFrameRate,
      hardwareBaseBitrate:
          hardwareBaseBitrate ?? this.hardwareBaseBitrate,
      audioBitrateKbps: audioBitrateKbps ?? this.audioBitrateKbps,
      bitrateCapFraction: bitrateCapFraction ?? this.bitrateCapFraction,
      minBitrateCap: minBitrateCap ?? this.minBitrateCap,
      maxBitrateCap: maxBitrateCap ?? this.maxBitrateCap,
      passthroughMaxBitrate:
          passthroughMaxBitrate ?? this.passthroughMaxBitrate,
      frameCount: frameCount ?? this.frameCount,
      frameWebpQuality: frameWebpQuality ?? this.frameWebpQuality,
      framesFromOriginal: framesFromOriginal ?? this.framesFromOriginal,
      extractAudio: extractAudio ?? this.extractAudio,
      tonemapHdr: tonemapHdr ?? this.tonemapHdr,
      encoderPreference: encoderPreference ?? this.encoderPreference,
      audioMode: audioMode ?? this.audioMode,
    );
  }

  @override
  List<Object?> get props => [
    maxLongSide,
    crf,
    x264Preset,
    maxFrameRate,
    hardwareBaseBitrate,
    audioBitrateKbps,
    bitrateCapFraction,
    minBitrateCap,
    maxBitrateCap,
    passthroughMaxBitrate,
    frameCount,
    frameWebpQuality,
    framesFromOriginal,
    extractAudio,
    tonemapHdr,
    encoderPreference,
    audioMode,
  ];
}
