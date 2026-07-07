import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/data/repository/my_ads_repository.dart';
import 'my_ads_event.dart';
import 'my_ads_state.dart';

class MyAdsBloc extends Bloc<MyAdsEvent, MyAdsState> {
  final MyAdsRepository repository;

  MyAdsBloc({required this.repository}) : super(MyAdsInitial()) {
    on<GetMyAdsRequested>(_onGetMyAdsRequested);
    on<DuplicateAdRequested>(_onDuplicateAdRequested);
  }

  Future<void> _onGetMyAdsRequested(
    GetMyAdsRequested event,
    Emitter<MyAdsState> emit,
  ) async {
    final currentState = state;
    if (currentState is MyAdsInitial ||
        (currentState is MyAdsLoaded && currentState.ads.isEmpty)) {
      emit(MyAdsLoading());
    }

    try {
      final response = await repository.fetchMyAds();
      if (response.success) {
        final List<MyAdModel> ads = response.ads
            .map((e) => e.toMyAdModel())
            .toList();
        emit(MyAdsLoaded(ads: ads, overview: response.overview));
      } else {
        emit(MyAdsFailure(message: 'Failed to fetch ads'));
      }
    } catch (e) {
      emit(MyAdsFailure(message: e.toString()));
    }
  }

  Future<void> _onDuplicateAdRequested(
    DuplicateAdRequested event,
    Emitter<MyAdsState> emit,
  ) async {
    emit(DuplicateAdLoading());
    try {
      final adTemplate = await repository.fetchAdForDuplicate(event.adId);
      emit(DuplicateAdSuccess(data: adTemplate));
    } catch (e) {
      emit(DuplicateAdFailure(message: e.toString()));
    }
  }
}
