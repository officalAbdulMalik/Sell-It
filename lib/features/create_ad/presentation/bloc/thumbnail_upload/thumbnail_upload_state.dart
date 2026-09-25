import 'package:equatable/equatable.dart';

abstract class ThumbnailUploadState extends Equatable {
  const ThumbnailUploadState();

  @override
  List<Object?> get props => [];
}

class ThumbnailUploadInitial extends ThumbnailUploadState {
  const ThumbnailUploadInitial();
}

class ThumbnailUploadInProgress extends ThumbnailUploadState {
  final String localPath;

  const ThumbnailUploadInProgress({required this.localPath});

  @override
  List<Object?> get props => [localPath];
}

class ThumbnailUploadSuccess extends ThumbnailUploadState {
  final String localPath;
  final String thumbnailKey;

  const ThumbnailUploadSuccess({
    required this.localPath,
    required this.thumbnailKey,
  });

  @override
  List<Object?> get props => [localPath, thumbnailKey];
}

class ThumbnailUploadFailure extends ThumbnailUploadState {
  final String message;
  final String? localPath;

  const ThumbnailUploadFailure({
    required this.message,
    this.localPath,
  });

  @override
  List<Object?> get props => [message, localPath];
}
