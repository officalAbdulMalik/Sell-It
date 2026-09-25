import 'package:equatable/equatable.dart';

abstract class ThumbnailUploadEvent extends Equatable {
  const ThumbnailUploadEvent();

  @override
  List<Object?> get props => [];
}

class UploadThumbnailRequested extends ThumbnailUploadEvent {
  final String adId;
  final String localPath;

  const UploadThumbnailRequested({
    required this.adId,
    required this.localPath,
  });

  @override
  List<Object?> get props => [adId, localPath];
}

class ResetThumbnail extends ThumbnailUploadEvent {
  const ResetThumbnail();
}
