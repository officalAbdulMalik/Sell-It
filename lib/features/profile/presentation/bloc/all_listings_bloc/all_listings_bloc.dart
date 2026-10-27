import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/profile/data/repository/profile_repository.dart';
import 'all_listings_event.dart';
import 'all_listings_state.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class AllListingsBloc extends Bloc<AllListingsEvent, AllListingsState> {
  final ProfileRepository _profileRepository;
  final String userId;
  final String listType;

  AllListingsBloc({
    required ProfileRepository profileRepository,
    required this.userId,
    required this.listType,
    required AllListingsLoaded initialState,
  }) : _profileRepository = profileRepository,
       super(initialState) {
    on<FetchNextPage>(_onFetchNextPage);
  }

  Future<void> _onFetchNextPage(
    FetchNextPage event,
    Emitter<AllListingsState> emit,
  ) async {
    final currentState = state;
    if (currentState is! AllListingsLoaded) return;
    if (currentState.hasReachedMax || currentState.isFetchingMore) return;

    emit(currentState.copyWith(isFetchingMore: true, errorMessage: null));

    try {
      final nextPage = currentState.currentPage + 1;
      final response = await _profileRepository.fetchPublicProfile(
        userId,
        page: nextPage,
      );

      if (response.success == true && response.data != null) {
        final data = response.data!;

        final targetList = listType == 'published'
            ? data.publishedListings
            : data.soldAds;

        final newItems = targetList?.data ?? [];
        final totalPages = targetList?.totalPages ?? currentState.totalPages;

        final hasReachedMax = nextPage >= totalPages || newItems.isEmpty;

        emit(
          currentState.copyWith(
            listings: List.of(currentState.listings)..addAll(newItems),
            currentPage: nextPage,
            totalPages: totalPages,
            hasReachedMax: hasReachedMax,
            isFetchingMore: false,
          ),
        );
      } else {
        emit(
          currentState.copyWith(
            isFetchingMore: false,
            errorMessage: AppLocale.tr.failedToFetchMoreListings,
          ),
        );
      }
    } catch (e) {
      emit(
        currentState.copyWith(
          isFetchingMore: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
