import 'dart:async';
import 'dart:io';

import 'package:cell_it/core/errors/exceptions.dart';
import 'package:cell_it/core/services/media/audio_extractor.dart';
import 'package:cell_it/core/services/media/ffmpeg_runner.dart';
import 'package:cell_it/core/services/media/frame_extractor.dart';
import 'package:cell_it/core/services/media/media_job_workspace.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_config.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_result.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_update.dart';
import 'package:cell_it/core/services/media/models/video_metadata.dart';
import 'package:cell_it/core/services/media/video_compressor.dart';
import 'package:cell_it/core/services/media/video_probe.dart';
import 'package:cell_it/core/localization/app_locale.dart';

/// Runs the whole on-device media pipeline for one video:
///
/// `probe -> compress -> capture frames -> extract audio -> re-probe`
///
/// Nothing here touches the network. The caller gets a stream of progress
/// updates ending in a [MediaPipelineCompleted] that carries local file paths.
class MediaPipelineService {
  /// Share of the overall progress bar each stage owns.
  static const Map<MediaPipelineStage, List<int>> _stageRanges = {
    MediaPipelineStage.probing: [0, 4],
    MediaPipelineStage.compressing: [4, 72],
    MediaPipelineStage.extractingFrames: [72, 88],
    MediaPipelineStage.extractingAudio: [88, 96],
    MediaPipelineStage.finalizing: [96, 100],
  };

  final FfmpegRunner _runner;
  final VideoProbe _probe;
  final VideoCompressor _compressor;
  final FrameExtractor _frameExtractor;
  final AudioExtractor _audioExtractor;

  MediaPipelineService._({
    required FfmpegRunner runner,
    required VideoProbe probe,
    required VideoCompressor compressor,
    required FrameExtractor frameExtractor,
    required AudioExtractor audioExtractor,
  }) : _runner = runner,
       _probe = probe,
       _compressor = compressor,
       _frameExtractor = frameExtractor,
       _audioExtractor = audioExtractor;

  factory MediaPipelineService() {
    final runner = FfmpegRunner();
    return MediaPipelineService._(
      runner: runner,
      probe: VideoProbe(),
      compressor: PackageVideoCompressor(),
      frameExtractor: FrameExtractor(runner),
      audioExtractor: AudioExtractor(runner),
    );
  }

  /// Seam for swapping the compression engine (for example for a platform
  /// hardware encoder) without touching any other stage.
  factory MediaPipelineService.withCompressor(
    VideoCompressor Function(FfmpegRunner runner) build,
  ) {
    final runner = FfmpegRunner();
    return MediaPipelineService._(
      runner: runner,
      probe: VideoProbe(),
      compressor: build(runner),
      frameExtractor: FrameExtractor(runner),
      audioExtractor: AudioExtractor(runner),
    );
  }

  /// Processes [sourcePath] and reports progress until completion.
  ///
  /// Errors arrive on the stream: [MediaProcessingCancelledException] when the
  /// job was cancelled, [MediaProcessingException] for everything else.
  Stream<MediaPipelineUpdate> process({
    required String sourcePath,
    MediaPipelineConfig config = const MediaPipelineConfig(),
  }) {
    final controller = StreamController<MediaPipelineUpdate>();

    controller.onListen = () {
      _run(controller, sourcePath, config);
    };
    controller.onCancel = () async {
      await cancel();
    };

    return controller.stream;
  }

  /// Stops the in-flight FFmpeg session. Safe to call at any time.
  Future<void> cancel() => _runner.cancel();

  Future<void> _run(
    StreamController<MediaPipelineUpdate> controller,
    String sourcePath,
    MediaPipelineConfig config,
  ) async {
    _runner.reset();

    final total = Stopwatch()..start();
    final stage = Stopwatch();
    final timings = <String, Duration>{};

    MediaJobWorkspace? workspace;

    void emit(MediaPipelineUpdate update) {
      if (!controller.isClosed) controller.add(update);
    }

    void report(MediaPipelineStage current, double fraction) {
      emit(
        MediaPipelineProgress(
          stage: current,
          percent: _overallPercent(current, fraction),
          stagePercent: (fraction.clamp(0.0, 1.0) * 100).round(),
          label: current.label,
        ),
      );
    }

    void closeStage(MediaPipelineStage current) {
      timings[current.key] = stage.elapsed;
      stage.reset();
    }

    try {
      // Old jobs from a previous session are cleaned up opportunistically.
      unawaited(MediaJobWorkspace.sweep());

      // ── 1. Probe ────────────────────────────────────────────────────────
      stage.start();
      report(MediaPipelineStage.probing, 0);
      workspace = await MediaJobWorkspace.create();
      final source = await _probe.probe(sourcePath);
      report(MediaPipelineStage.probing, 1);
      closeStage(MediaPipelineStage.probing);

      // ── 2. Compress ─────────────────────────────────────────────────────
      // Skipped again — the original file is used as-is. Left commented out
      // (not deleted) so it's easy to switch back on.
      //
      // IMPORTANT: this is what normalizes whatever the camera produced
      // (HEVC, high bitrate, 4K, odd rotation metadata) into a broadly-
      // compatible H.264 file. The LAST time this was skipped, raw camera
      // output fed straight to local playback (AppVideoPlayer on the
      // preview/review/ad-preview screens — the video still plays locally
      // through this whole flow) crashed some Android devices' hardware
      // decoder with a native SIGABRT in MediaCodec_loop — not something
      // catchable from Dart. That risk is back while this stays commented
      // out.
      _runner.ensureActive();
      report(MediaPipelineStage.compressing, 0);
      final outcome = CompressionOutcome(
        outputPath: source.path,
        transcoded: false,
        encoder: 'skip',
        summary: 'Compression skipped: using the original file as-is.',
      );
      final output = source;
      // final compressedPath = workspace.file('compressed.mp4');
      // var outcome = await _compressor.compress(
      //   source: source,
      //   outputPath: compressedPath,
      //   config: config,
      //   onProgress: (fraction) =>
      //       report(MediaPipelineStage.compressing, fraction),
      // );
      // var output = await _probe.probe(outcome.outputPath);
      //
      // // A re-encode that ends up bigger than the source is a loss on both
      // // counts. When the source is already H.264 it can simply be remuxed.
      // if (outcome.transcoded &&
      //     output.sizeBytes >= source.sizeBytes &&
      //     source.bitrate > 0 &&
      //     !source.isHdr &&
      //     source.videoCodec.toLowerCase() == 'h264') {
      //   final passthroughPath = workspace.file('passthrough.mp4');
      //   await _compressor.compress(
      //     source: source,
      //     outputPath: passthroughPath,
      //     config: config.copyWith(
      //       maxLongSide: source.longestSide,
      //       passthroughMaxBitrate: source.bitrate + 1,
      //       maxFrameRate: source.frameRate.ceil() + 2,
      //     ),
      //   );
      //   outcome = CompressionOutcome(
      //     outputPath: passthroughPath,
      //     transcoded: false,
      //     encoder: 'copy',
      //     summary:
      //         'Kept the original stream: re-encoding produced a larger file.',
      //   );
      //   output = await _probe.probe(passthroughPath);
      //
      //   // The discarded re-encode would otherwise sit in the workspace
      //   // until the 24 hour sweep.
      //   try {
      //     await File(compressedPath).delete();
      //   } catch (_) {
      //     // Not worth surfacing.
      //   }
      // }

      report(MediaPipelineStage.compressing, 1);
      closeStage(MediaPipelineStage.compressing);

      // ── 3. Frames ───────────────────────────────────────────────────────
      _runner.ensureActive();
      report(MediaPipelineStage.extractingFrames, 0);
      final framesDirectory = await workspace.subDirectory('frames');

      // Screenshots are taken from the untouched original by default, so they
      // are sharper than anything the compressed copy could give.
      final VideoMetadata frameSource = config.framesFromOriginal
          ? source
          : output;

      final frames = await _frameExtractor.extract(
        source: frameSource,
        sourcePath: frameSource.path,
        outputDirectory: framesDirectory,
        config: config,
        onProgress: (fraction) =>
            report(MediaPipelineStage.extractingFrames, fraction),
      );

      closeStage(MediaPipelineStage.extractingFrames);

      // ── 4. Audio ────────────────────────────────────────────────────────
      _runner.ensureActive();
      report(MediaPipelineStage.extractingAudio, 0);
      ExtractedAudio? audio;
      String? audioSkippedReason;

      if (config.extractAudio) {
        final audioOutcome = await _audioExtractor.extract(
          source: source,
          outputPath: workspace.file('audio.m4a'),
          config: config,
        );
        audio = audioOutcome.audio;
        audioSkippedReason = audioOutcome.skippedReason;
      } else {
        audioSkippedReason = 'Audio extraction was disabled for this run.';
      }
      report(MediaPipelineStage.extractingAudio, 1);
      closeStage(MediaPipelineStage.extractingAudio);

      // ── 5. Finalise ─────────────────────────────────────────────────────
      _runner.ensureActive();
      report(MediaPipelineStage.finalizing, 1);
      closeStage(MediaPipelineStage.finalizing);
      total.stop();

      emit(
        MediaPipelineCompleted(
          MediaPipelineResult(
            source: source,
            output: output,
            originalVideoPath: sourcePath,
            compressedVideoPath: outcome.outputPath,
            transcoded: outcome.transcoded,
            compressionSummary: outcome.summary,
            frames: frames,
            audio: audio,
            audioSkippedReason: audioSkippedReason,
            elapsed: total.elapsed,
            stageTimings: timings,
            workspacePath: workspace.path,
          ),
        ),
      );

      await controller.close();
    } on MediaProcessingCancelledException catch (error) {
      await workspace?.delete();
      if (!controller.isClosed) {
        controller.addError(error);
        await controller.close();
      }
    } catch (error) {
      await workspace?.delete();
      if (!controller.isClosed) {
        controller.addError(
          error is MediaProcessingException
              ? error
              : MediaProcessingException(
                  AppLocale.tr.videoCouldNotBeProcessed,
                  details: error.toString(),
                ),
        );
        await controller.close();
      }
    }
  }

  int _overallPercent(MediaPipelineStage stage, double fraction) {
    final range = _stageRanges[stage] ?? const [0, 100];
    final start = range.first;
    final end = range.last;
    final value = start + (end - start) * fraction.clamp(0.0, 1.0);
    return value.round().clamp(0, 100).toInt();
  }
}
