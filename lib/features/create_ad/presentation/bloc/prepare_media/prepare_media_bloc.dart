import 'dart:async';

import 'package:cell_it/core/errors/exceptions.dart';
import 'package:cell_it/core/services/media/media_pipeline_service.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_update.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'prepare_media_event.dart';
import 'prepare_media_state.dart';
import 'package:cell_it/core/localization/app_locale.dart';

/// Drives the on-device media pipeline and exposes it as state.
///
/// The BLoC owns no FFmpeg logic of its own: it subscribes to the service's
/// progress stream and translates it, which keeps the presentation layer free
/// of any media processing detail.
class PrepareMediaBloc extends Bloc<PrepareMediaEvent, PrepareMediaState> {
  final MediaPipelineService _pipeline;

  StreamSubscription<MediaPipelineUpdate>? _subscription;
  String _sourcePath = '';

  PrepareMediaBloc({required MediaPipelineService pipeline})
    : _pipeline = pipeline,
      super(const PrepareMediaInitial()) {
    on<PrepareMediaStarted>(_onStarted);
    on<PrepareMediaUpdateReceived>(_onUpdateReceived);
    on<PrepareMediaFailed>(_onFailed);
    on<PrepareMediaCancelRequested>(_onCancelRequested);
    on<PrepareMediaReset>(_onReset);
  }

  Future<void> _onStarted(
    PrepareMediaStarted event,
    Emitter<PrepareMediaState> emit,
  ) async {
    await _subscription?.cancel();
    _subscription = null;
    _sourcePath = event.sourcePath;

    emit(
      PrepareMediaInProgress(
        stage: MediaPipelineStage.probing,
        percent: 0,
        stagePercent: 0,
        label: MediaPipelineStage.probing.label,
        sourcePath: _sourcePath,
      ),
    );

    _subscription = _pipeline
        .process(sourcePath: event.sourcePath, config: event.config)
        .listen(
          (update) {
            if (!isClosed) add(PrepareMediaUpdateReceived(update));
          },
          onError: (Object error) {
            if (isClosed) return;
            if (error is MediaProcessingCancelledException) {
              add(
                PrepareMediaFailed(
                  message: AppLocale.tr.processingCancelled,
                  cancelled: true,
                ),
              );
            } else if (error is MediaProcessingException) {
              add(PrepareMediaFailed(message: error.message));
            } else {
              add(PrepareMediaFailed(message: error.toString()));
            }
          },
          cancelOnError: true,
        );
  }

  void _onUpdateReceived(
    PrepareMediaUpdateReceived event,
    Emitter<PrepareMediaState> emit,
  ) {
    final update = event.update;

    switch (update) {
      case MediaPipelineProgress():
        emit(
          PrepareMediaInProgress(
            stage: update.stage,
            percent: update.percent,
            stagePercent: update.stagePercent,
            label: update.label,
            sourcePath: _sourcePath,
          ),
        );
      case MediaPipelineCompleted():
        emit(PrepareMediaReady(update.result));
    }
  }

  void _onFailed(PrepareMediaFailed event, Emitter<PrepareMediaState> emit) {
    if (state is PrepareMediaReady) return;
    emit(
      event.cancelled
          ? const PrepareMediaCancelled()
          : PrepareMediaFailure(event.message),
    );
  }

  Future<void> _onCancelRequested(
    PrepareMediaCancelRequested event,
    Emitter<PrepareMediaState> emit,
  ) async {
    await _pipeline.cancel();
    await _subscription?.cancel();
    _subscription = null;
    if (state is! PrepareMediaReady) {
      emit(const PrepareMediaCancelled());
    }
  }

  void _onReset(PrepareMediaReset event, Emitter<PrepareMediaState> emit) {
    emit(const PrepareMediaInitial());
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await _pipeline.cancel();
    return super.close();
  }
}
