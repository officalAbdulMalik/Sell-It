import 'package:bloc/bloc.dart';
import 'package:cell_it/features/app_reviews/data/repository/app_review_repository.dart';
import 'app_review_event.dart';
import 'app_review_state.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class AppReviewBloc extends Bloc<AppReviewEvent, AppReviewState> {
  final AppReviewRepository _appReviewRepository;

  AppReviewBloc(this._appReviewRepository) : super(AppReviewInitial()) {
    on<FetchAppReviewsEvent>(_onFetchAppReviews);
    on<PostAppReviewEvent>(_onPostAppReview);
  }

  Future<void> _onFetchAppReviews(
    FetchAppReviewsEvent event,
    Emitter<AppReviewState> emit,
  ) async {
    emit(AppReviewLoading());
    try {
      final response = await _appReviewRepository.getAppReviews(
        page: event.page,
        limit: event.limit,
      );
      if (response.success == true && response.data != null) {
        emit(AppReviewLoaded(response.data!));
      } else {
        emit(
          AppReviewError(
            response.message ?? AppLocale.tr.failedToLoadAppReviews,
          ),
        );
      }
    } catch (e) {
      emit(AppReviewError(e.toString()));
    }
  }

  Future<void> _onPostAppReview(
    PostAppReviewEvent event,
    Emitter<AppReviewState> emit,
  ) async {
    emit(AppReviewPostLoading());
    try {
      final response = await _appReviewRepository.postAppReview(
        rating: event.rating,
        feedback: event.feedback,
        platform: event.platform,
      );
      if (response['success'] == true) {
        emit(
          AppReviewPostSuccess(
            response['message'] ?? 'Review submitted successfully.',
          ),
        );
      } else {
        emit(
          AppReviewPostError(response['message'] ?? 'Failed to submit review'),
        );
      }
    } catch (e) {
      emit(AppReviewPostError(e.toString()));
    }
  }
}
