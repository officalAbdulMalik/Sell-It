import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_result.dart';
import 'package:cell_it/features/create_ad/data/repository/listing_upload_repository.dart';
import 'listing_upload_event.dart';
import 'listing_upload_state.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class ListingUploadBloc extends Bloc<ListingUploadEvent, ListingUploadState> {
  final ListingUploadRepository _repository;
  MediaPipelineResult? _lastMedia;

  ListingUploadBloc({required ListingUploadRepository repository})
    : _repository = repository,
      super(const ListingUploadInitial()) {
    on<ListingUploadRequested>(_onUploadRequested);
    on<ListingUploadProgressUpdated>(_onProgressUpdated);
    on<ListingUploadCompleted>(_onCompleted);
    on<ListingUploadRetry>(_onRetry);
    on<ListingUploadReset>(_onReset);
  }

  Future<void> _onUploadRequested(
    ListingUploadRequested event,
    Emitter<ListingUploadState> emit,
  ) async {
    _lastMedia = event.media;
    emit(ListingUploadSigning(media: event.media));

    try {
      final sign = await _repository.requestUploadSign(
        frameCount: 8,
        includeAudio: true,
        includeVideo: false,
      );

      if (isClosed) return;

      emit(
        ListingUploadInProgress(
          percent: 20,
          status: AppLocale.tr.uploadingAudioFrames,
          media: event.media,
          signResponse: sign,
        ),
      );

      await _repository.uploadMedia(
        media: event.media,
        sign: sign,
        includeVideo: false,
        onProgress: (progress, status) {
          if (!isClosed) {
            final calculatedPercent = (20 + (progress * 80)).toInt();
            add(
              ListingUploadProgressUpdated(
                percent: calculatedPercent,
                status: status,
                signResponse: sign,
              ),
            );
          }
        },
      );

      if (isClosed) return;

      // Dispatch completed event into the queue so it runs after all progress events
      add(ListingUploadCompleted(signResponse: sign, media: event.media));
    } catch (e) {
      debugPrint('=== LISTING_UPLOAD_BLOC_EXCEPTION === $e');
      if (!isClosed) {
        emit(ListingUploadFailure(message: e.toString(), media: event.media));
      }
    }
  }

  void _onCompleted(
    ListingUploadCompleted event,
    Emitter<ListingUploadState> emit,
  ) {
    emit(
      ListingUploadSuccess(
        signResponse: event.signResponse,
        media: event.media,
      ),
    );
  }

  void _onProgressUpdated(
    ListingUploadProgressUpdated event,
    Emitter<ListingUploadState> emit,
  ) {
    // If upload already finished or failed, ignore trailing progress updates
    if (state is ListingUploadSuccess || state is ListingUploadFailure) {
      return;
    }
    if (_lastMedia != null && event.signResponse != null) {
      emit(
        ListingUploadInProgress(
          percent: event.percent,
          status: event.status,
          media: _lastMedia!,
          signResponse: event.signResponse!,
        ),
      );
    }
  }

  void _onRetry(ListingUploadRetry event, Emitter<ListingUploadState> emit) {
    if (_lastMedia != null) {
      add(ListingUploadRequested(media: _lastMedia!));
    }
  }

  void _onReset(ListingUploadReset event, Emitter<ListingUploadState> emit) {
    _lastMedia = null;
    emit(const ListingUploadInitial());
  }
}
