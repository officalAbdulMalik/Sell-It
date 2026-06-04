import 'package:equatable/equatable.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';

abstract class AnalyzeVideoEvent extends Equatable {
  const AnalyzeVideoEvent();

  @override
  List<Object?> get props => [];
}

class AnalyzeVideoRequested extends AnalyzeVideoEvent {
  final String videoPath;

  const AnalyzeVideoRequested({required this.videoPath});

  @override
  List<Object?> get props => [videoPath];
}

class UpdateAssessmentRequested extends AnalyzeVideoEvent {
  final AnalyzeVideoResponseModel data;

  const UpdateAssessmentRequested({required this.data});

  @override
  List<Object?> get props => [data];
}
