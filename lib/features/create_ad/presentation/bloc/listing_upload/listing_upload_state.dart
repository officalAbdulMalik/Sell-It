import 'package:equatable/equatable.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_result.dart';
import 'package:cell_it/features/create_ad/data/models/listing_upload_sign_response.dart';

abstract class ListingUploadState extends Equatable {
  const ListingUploadState();

  @override
  List<Object?> get props => [];
}

class ListingUploadInitial extends ListingUploadState {
  const ListingUploadInitial();
}

class ListingUploadSigning extends ListingUploadState {
  final MediaPipelineResult media;

  const ListingUploadSigning({required this.media});

  @override
  List<Object?> get props => [media];
}

class ListingUploadInProgress extends ListingUploadState {
  final int percent;
  final String status;
  final MediaPipelineResult media;
  final ListingUploadSignResponse signResponse;

  const ListingUploadInProgress({
    required this.percent,
    required this.status,
    required this.media,
    required this.signResponse,
  });

  @override
  List<Object?> get props => [percent, status, media, signResponse];
}

class ListingUploadSuccess extends ListingUploadState {
  final ListingUploadSignResponse signResponse;
  final MediaPipelineResult media;

  const ListingUploadSuccess({
    required this.signResponse,
    required this.media,
  });

  @override
  List<Object?> get props => [signResponse, media];
}

class ListingUploadFailure extends ListingUploadState {
  final String message;
  final MediaPipelineResult media;

  const ListingUploadFailure({
    required this.message,
    required this.media,
  });

  @override
  List<Object?> get props => [message, media];
}
