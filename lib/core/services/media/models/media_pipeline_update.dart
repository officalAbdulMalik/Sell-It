import 'package:equatable/equatable.dart';

import 'media_pipeline_result.dart';
import 'package:cell_it/core/localization/app_locale.dart';

/// The ordered stages of a pipeline run.
enum MediaPipelineStage {
  probing,
  compressing,
  extractingFrames,
  extractingAudio,
  finalizing,
  completed,
}

extension MediaPipelineStageX on MediaPipelineStage {
  /// Key used for the timings map on [MediaPipelineResult].
  String get key => name;

  String get label {
    switch (this) {
      case MediaPipelineStage.probing:
        return AppLocale.tr.stageReadingVideo;
      case MediaPipelineStage.compressing:
        return AppLocale.tr.stageCompressingVideo;
      case MediaPipelineStage.extractingFrames:
        return AppLocale.tr.stageCapturingFrames;
      case MediaPipelineStage.extractingAudio:
        return AppLocale.tr.stageExtractingAudio;
      case MediaPipelineStage.finalizing:
        return AppLocale.tr.stageFinishingUp;
      case MediaPipelineStage.completed:
        return AppLocale.tr.stageReady;
    }
  }
}

/// Anything the pipeline emits while it runs.
sealed class MediaPipelineUpdate extends Equatable {
  const MediaPipelineUpdate();
}

/// Progress tick. [percent] is the overall 0-100 value across every stage,
/// [stagePercent] is progress within the current stage only.
class MediaPipelineProgress extends MediaPipelineUpdate {
  final MediaPipelineStage stage;
  final int percent;
  final int stagePercent;
  final String label;

  const MediaPipelineProgress({
    required this.stage,
    required this.percent,
    required this.stagePercent,
    required this.label,
  });

  @override
  List<Object?> get props => [stage, percent, stagePercent, label];
}

/// Terminal update carrying the produced files.
class MediaPipelineCompleted extends MediaPipelineUpdate {
  final MediaPipelineResult result;

  const MediaPipelineCompleted(this.result);

  @override
  List<Object?> get props => [result];
}
