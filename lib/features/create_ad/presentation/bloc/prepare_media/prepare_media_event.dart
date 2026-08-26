import 'package:cell_it/core/services/media/models/media_pipeline_config.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_update.dart';
import 'package:equatable/equatable.dart';

abstract class PrepareMediaEvent extends Equatable {
  const PrepareMediaEvent();

  @override
  List<Object?> get props => [];
}

/// Starts the on-device pipeline for the picked video.
class PrepareMediaStarted extends PrepareMediaEvent {
  final String sourcePath;
  final MediaPipelineConfig config;

  const PrepareMediaStarted({
    required this.sourcePath,
    this.config = const MediaPipelineConfig(),
  });

  @override
  List<Object?> get props => [sourcePath, config];
}

/// Emitted by the pipeline stream. Internal to the BLoC.
class PrepareMediaUpdateReceived extends PrepareMediaEvent {
  final MediaPipelineUpdate update;

  const PrepareMediaUpdateReceived(this.update);

  @override
  List<Object?> get props => [update];
}

/// Emitted when the pipeline stream errors. Internal to the BLoC.
class PrepareMediaFailed extends PrepareMediaEvent {
  final String message;
  final bool cancelled;

  const PrepareMediaFailed({required this.message, this.cancelled = false});

  @override
  List<Object?> get props => [message, cancelled];
}

/// User asked to stop, e.g. left the screen mid-compression.
class PrepareMediaCancelRequested extends PrepareMediaEvent {
  const PrepareMediaCancelRequested();
}

/// Clears the last result so another video can be processed.
class PrepareMediaReset extends PrepareMediaEvent {
  const PrepareMediaReset();
}
