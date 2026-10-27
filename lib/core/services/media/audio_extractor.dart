import 'dart:io';

import 'package:cell_it/core/services/media/ffmpeg_runner.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_config.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_result.dart';
import 'package:cell_it/core/services/media/models/video_metadata.dart';
import 'package:cell_it/core/localization/app_locale.dart';

/// Result of the audio stage: either a file, or a reason there is none.
class AudioExtractionOutcome {
  final ExtractedAudio? audio;
  final String? skippedReason;

  const AudioExtractionOutcome.extracted(ExtractedAudio this.audio)
    : skippedReason = null;

  const AudioExtractionOutcome.skipped(String this.skippedReason)
    : audio = null;
}

/// Pulls the audio track out of the video into a standalone .m4a.
///
/// Always reads the *original* file, never the compressed copy, so the track
/// is one generation away from the microphone rather than two.
class AudioExtractor {
  final FfmpegRunner _runner;

  AudioExtractor(this._runner);

  Future<AudioExtractionOutcome> extract({
    required VideoMetadata source,
    required String outputPath,
    required MediaPipelineConfig config,
  }) async {
    if (!source.hasAudio) {
      return AudioExtractionOutcome.skipped(AppLocale.tr.noAudioTrack);
    }

    final isAac = (source.audioCodec ?? '').toLowerCase() == 'aac';
    final canCopy = config.audioMode == AudioExtractionMode.copy && isAac;

    await _runner.run(
      _argumentsFor(
        source: source,
        outputPath: outputPath,
        config: config,
        canCopy: canCopy,
      ),
      totalDurationMs: source.durationMs,
    );

    final file = File(outputPath);
    if (!await file.exists() || await file.length() == 0) {
      return AudioExtractionOutcome.skipped(AppLocale.tr.audioExtractFailed);
    }

    return AudioExtractionOutcome.extracted(
      ExtractedAudio(
        path: outputPath,
        sizeBytes: await file.length(),
        codec: canCopy ? (source.audioCodec ?? 'aac') : 'aac',
        sampleRate: canCopy
            ? (source.audioSampleRate ?? 44100)
            : (config.audioMode == AudioExtractionMode.speech ? 16000 : 44100),
        channels: canCopy
            ? (source.audioChannels ?? 2)
            : (config.audioMode == AudioExtractionMode.speech ? 1 : 2),
        duration: source.duration,
        losslessCopy: canCopy,
      ),
    );
  }

  List<String> _argumentsFor({
    required VideoMetadata source,
    required String outputPath,
    required MediaPipelineConfig config,
    required bool canCopy,
  }) {
    // Bit-exact remux of the original AAC track: no decode, no re-encode,
    // finishes in milliseconds.
    if (canCopy) {
      return <String>[
        '-hide_banner',
        '-y',
        '-i',
        source.path,
        '-vn',
        '-map',
        '0:a:0',
        '-c:a',
        'copy',
        '-movflags',
        '+faststart',
        outputPath,
      ];
    }

    // Speech mode: 16 kHz mono is the shape transcription engines expect and
    // is roughly a tenth of the size of the full-fidelity track.
    if (config.audioMode == AudioExtractionMode.speech) {
      return <String>[
        '-hide_banner',
        '-y',
        '-i',
        source.path,
        '-vn',
        '-map',
        '0:a:0',
        '-ac',
        '1',
        '-ar',
        '16000',
        '-c:a',
        'aac',
        '-b:a',
        '64k',
        '-movflags',
        '+faststart',
        outputPath,
      ];
    }

    // Source is not AAC (rare, e.g. PCM in a MOV): normalise it once.
    return <String>[
      '-hide_banner',
      '-y',
      '-i',
      source.path,
      '-vn',
      '-map',
      '0:a:0',
      '-c:a',
      'aac',
      '-b:a',
      '${config.audioBitrateKbps}k',
      '-ar',
      '44100',
      '-movflags',
      '+faststart',
      outputPath,
    ];
  }
}
