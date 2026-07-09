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
  final AnalyzeVideoResponseModel data;
  final List<String> deletedImages;
  final List<String> newImages;

  const UpdateAssessmentRequested({
    required this.data,
    this.deletedImages = const [],
    this.newImages = const [],
  });

  @override
  List<Object?> get props => [data, deletedImages, newImages];
}
