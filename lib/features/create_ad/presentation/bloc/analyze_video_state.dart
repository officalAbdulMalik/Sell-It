import 'package:equatable/equatable.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';

abstract class AnalyzeVideoState extends Equatable {
  const AnalyzeVideoState();

  @override
  List<Object?> get props => [];
}

class AnalyzeVideoInitial extends AnalyzeVideoState {}

class AnalyzeVideoLoading extends AnalyzeVideoState {}

class AnalyzeVideoSuccess extends AnalyzeVideoState {
  final AnalyzeVideoResponseModel data;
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
