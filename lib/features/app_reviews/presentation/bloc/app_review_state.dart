import 'package:cell_it/features/app_reviews/data/models/app_review_model.dart';

abstract class AppReviewState {}

class AppReviewInitial extends AppReviewState {}

class AppReviewLoading extends AppReviewState {}

class AppReviewLoaded extends AppReviewState {
  final AppReviewData data;
  AppReviewLoaded(this.data);
}

class AppReviewError extends AppReviewState {
  final String message;
  AppReviewError(this.message);
}

class AppReviewPostLoading extends AppReviewState {}

class AppReviewPostSuccess extends AppReviewState {
  final String message;
  AppReviewPostSuccess(this.message);
}

class AppReviewPostError extends AppReviewState {
  final String message;
  AppReviewPostError(this.message);
}
