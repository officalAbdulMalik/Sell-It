import 'package:cell_it/core/services/media/models/media_pipeline_result.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_update.dart';
import 'package:equatable/equatable.dart';

abstract class PrepareMediaState extends Equatable {
  const PrepareMediaState();

  @override
  List<Object?> get props => [];
}

class PrepareMediaInitial extends PrepareMediaState {
  const PrepareMediaInitial();
}

/// The pipeline is running. [percent] is the overall 0-100 value.
class PrepareMediaInProgress extends PrepareMediaState {
  final MediaPipelineStage stage;
  final int percent;
  final int stagePercent;
  final String label;
  final String sourcePath;

  const PrepareMediaInProgress({
    required this.stage,
    required this.percent,
    required this.stagePercent,
    required this.label,
    required this.sourcePath,
  });

  @override
  List<Object?> get props => [stage, percent, stagePercent, label, sourcePath];
}

/// Every artefact is on disk and ready to be previewed or uploaded.
class PrepareMediaReady extends PrepareMediaState {
  final MediaPipelineResult result;

  const PrepareMediaReady(this.result);

  @override
  List<Object?> get props => [result];
}

class PrepareMediaFailure extends PrepareMediaState {
  final String message;

  const PrepareMediaFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class PrepareMediaCancelled extends PrepareMediaState {
  const PrepareMediaCancelled();
}
