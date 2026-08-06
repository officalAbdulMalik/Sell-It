import 'package:equatable/equatable.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';

abstract class AnalyzeVideoState extends Equatable {
  const AnalyzeVideoState();

  @override
  List<Object?> get props => [];
}

class AnalyzeVideoInitial extends AnalyzeVideoState {}

class AnalyzeVideoLoading extends AnalyzeVideoState {}

class AnalyzeVideoProgressState extends AnalyzeVideoState {
  final int percent;
  final String currentStep;
  final Map<String, dynamic> statusMatrix;

  const AnalyzeVideoProgressState({
    required this.percent,
    required this.currentStep,
    required this.statusMatrix,
  });

  @override
  List<Object> get props => [percent, currentStep, statusMatrix];
}

/// Emitted when [POST buyback/analyze] returns successfully.
/// [data] carries the new AI response shape.
/// [videoPath] is the original local file path of the video.
class AnalyzeVideoSuccess extends AnalyzeVideoState {
  final BuybackAnalyzeResponseModel data;
  final String videoPath;

  const AnalyzeVideoSuccess({required this.data, required this.videoPath});

  @override
  List<Object?> get props => [data, videoPath];
}

class AnalyzeVideoFailure extends AnalyzeVideoState {
  final String message;

  const AnalyzeVideoFailure({required this.message});

  @override
  List<Object?> get props => [message];
}

class UpdateAssessmentLoading extends AnalyzeVideoState {}

class UpdateAssessmentSuccess extends AnalyzeVideoState {
  final String message;

  const UpdateAssessmentSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

class UpdateAssessmentFailure extends AnalyzeVideoState {
  final String message;

  const UpdateAssessmentFailure({required this.message});

  @override
  List<Object?> get props => [message];
}
