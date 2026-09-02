import 'package:equatable/equatable.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';

abstract class AnalyzeVideoEvent extends Equatable {
  const AnalyzeVideoEvent();

  @override
  List<Object?> get props => [];
}

/// Triggered once the video, frames, thumbnail and audio are already
/// uploaded to storage (via the pre-signed URLs from `upload/sign`) and the
/// server should be asked to generate the listing from them.
class AnalyzeVideoRequested extends AnalyzeVideoEvent {
  final String adId;
  final List<String> frameKeys;
  final String thumbnailKey;
  final String audioKey;
  final String videoKey;

  /// Local path of the compressed video, kept only to preview it on this
  /// screen and hand it to the review screen afterwards.
  final String localVideoPath;

  /// Extra images picked by the user from the gallery, forwarded unchanged.
  final List<String> imagePaths;

  final Map<String, dynamic>? location;
  final Map<String, dynamic>? deviceHints;

  const AnalyzeVideoRequested({
    required this.adId,
    required this.frameKeys,
    required this.thumbnailKey,
    required this.audioKey,
    required this.videoKey,
    required this.localVideoPath,
    this.imagePaths = const [],
    this.location,
    this.deviceHints,
  });

  @override
  List<Object?> get props => [
    adId,
    frameKeys,
    thumbnailKey,
    audioKey,
    videoKey,
    localVideoPath,
    imagePaths,
    location,
    deviceHints,
  ];
}

class AnalyzeVideoProgressUpdated extends AnalyzeVideoEvent {
  final int percent;
  final String currentStep;
  final Map<String, dynamic> statusMatrix;

  const AnalyzeVideoProgressUpdated({
    required this.percent,
    required this.currentStep,
    required this.statusMatrix,
  });

  @override
  List<Object?> get props => [percent, currentStep, statusMatrix];
}

/// Publish tapped on the preview screen: `POST /listing/:adId/publish`.
class PublishListingRequested extends AnalyzeVideoEvent {
  final BuybackAnalyzeResponseModel data;

  /// Storage key of the manually-picked thumbnail (already uploaded via
  /// `POST /listing/:adId/upload/sign`), e.g.
  /// `ads/<adId>/<adId>-thumbnail-raw.webp` — not a URL.
  final String thumbnailKey;
  final String? city;
  final String? address;
  final double? lat;
  final double? lng;

  const PublishListingRequested({
    required this.data,
    required this.thumbnailKey,
    this.city,
    this.address,
    this.lat,
    this.lng,
  });

  @override
  List<Object?> get props => [data, thumbnailKey, city, address, lat, lng];
}

class AnalyzeVideoCompletedEvent extends AnalyzeVideoEvent {
  final BuybackAnalyzeResponseModel data;
  final String videoPath;

  const AnalyzeVideoCompletedEvent({
    required this.data,
    required this.videoPath,
  });

  @override
  List<Object?> get props => [data, videoPath];
}

class AnalyzeVideoFailedEvent extends AnalyzeVideoEvent {
  final String message;

  const AnalyzeVideoFailedEvent({required this.message});

  @override
  List<Object?> get props => [message];
}
