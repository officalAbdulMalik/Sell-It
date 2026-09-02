import 'package:equatable/equatable.dart';

import 'media_pipeline_result.dart';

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
        return 'Reading video';
      case MediaPipelineStage.compressing:
        return 'Compressing video';
      case MediaPipelineStage.extractingFrames:
        return 'Capturing frames';
      case MediaPipelineStage.extractingAudio:
        return 'Extracting audio';
      case MediaPipelineStage.finalizing:
        return 'Finishing up';
      case MediaPipelineStage.completed:
        return 'Ready';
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
