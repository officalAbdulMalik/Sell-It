import 'package:equatable/equatable.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';

abstract class AnalyzeVideoEvent extends Equatable {
  const AnalyzeVideoEvent();

  @override
  List<Object?> get props => [];
}

/// Triggered when the user confirms the video (and optional extra images)
/// and wants the AI to analyze them.
class AnalyzeVideoRequested extends AnalyzeVideoEvent {
  final String videoPath;

  /// Extra images picked by the user from the gallery (in addition to the
  /// 6 frames the BLoC will extract from [videoPath]).
  final List<String> imagePaths;

  const AnalyzeVideoRequested({
    required this.videoPath,
    this.imagePaths = const [],
  });

  @override
  List<Object?> get props => [videoPath, imagePaths];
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

class UpdateAssessmentRequested extends AnalyzeVideoEvent {
  final BuybackAnalyzeResponseModel data;
  final String thumbnailUrl;
  final String? city;
  final String? address;
  final double? lat;
  final double? lng;

  const UpdateAssessmentRequested({
    required this.data,
    required this.thumbnailUrl,
    this.city,
    this.address,
    this.lat,
    this.lng,
  });

  @override
  List<Object?> get props => [data, thumbnailUrl, city, address, lat, lng];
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
