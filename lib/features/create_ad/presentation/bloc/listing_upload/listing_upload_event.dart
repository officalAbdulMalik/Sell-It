import 'package:equatable/equatable.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_result.dart';
import 'package:cell_it/features/create_ad/data/models/listing_upload_sign_response.dart';

abstract class ListingUploadEvent extends Equatable {
  const ListingUploadEvent();

  @override
  List<Object?> get props => [];
}

/// Kicks off the pre-signed URL request followed by media upload.
class ListingUploadRequested extends ListingUploadEvent {
  final MediaPipelineResult media;

  const ListingUploadRequested({required this.media});

  @override
  List<Object?> get props => [media];
}

/// Emitted internally to update upload progress.
class ListingUploadProgressUpdated extends ListingUploadEvent {
  final int percent;
  final String status;
  final ListingUploadSignResponse? signResponse;

  const ListingUploadProgressUpdated({
    required this.percent,
    required this.status,
    this.signResponse,
  });

  @override
  List<Object?> get props => [percent, status, signResponse];
}

/// Emitted when all files are uploaded to storage.
class ListingUploadCompleted extends ListingUploadEvent {
  final ListingUploadSignResponse signResponse;
  final MediaPipelineResult media;

  const ListingUploadCompleted({
    required this.signResponse,
    required this.media,
  });

  @override
  List<Object?> get props => [signResponse, media];
}

/// Retry upload after failure.
class ListingUploadRetry extends ListingUploadEvent {
  const ListingUploadRetry();
}

/// Reset upload state back to initial.
class ListingUploadReset extends ListingUploadEvent {
  const ListingUploadReset();
}
