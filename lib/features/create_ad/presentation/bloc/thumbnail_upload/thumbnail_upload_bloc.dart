import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/create_ad/data/repository/listing_upload_repository.dart';
import 'thumbnail_upload_event.dart';
import 'thumbnail_upload_state.dart';

class ThumbnailUploadBloc
    extends Bloc<ThumbnailUploadEvent, ThumbnailUploadState> {
  final ListingUploadRepository _repository;

  ThumbnailUploadBloc({required ListingUploadRepository repository})
    : _repository = repository,
      super(const ThumbnailUploadInitial()) {
    on<UploadThumbnailRequested>(_onUploadThumbnail);
    on<ResetThumbnail>(_onReset);
  }

  Future<void> _onUploadThumbnail(
    UploadThumbnailRequested event,
    Emitter<ThumbnailUploadState> emit,
  ) async {
    emit(ThumbnailUploadInProgress(localPath: event.localPath));

    try {
      final key = await _repository.uploadThumbnail(
        adId: event.adId,
        localPath: event.localPath,
      );

      if (isClosed) return;

      emit(
        ThumbnailUploadSuccess(localPath: event.localPath, thumbnailKey: key),
      );
    } catch (e) {
      debugPrint('=== THUMBNAIL_UPLOAD_BLOC_ERROR === $e');
      if (!isClosed) {
        emit(
          ThumbnailUploadFailure(
            message: e.toString(),
            localPath: event.localPath,
          ),
        );
      }
    }
  }

  void _onReset(ResetThumbnail event, Emitter<ThumbnailUploadState> emit) {
    emit(const ThumbnailUploadInitial());
  }
}
