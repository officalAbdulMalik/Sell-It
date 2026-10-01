import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/data/models/my_ads_response_model.dart';
import 'package:cell_it/features/my_ads/data/repository/my_ads_repository.dart';
import 'my_ads_event.dart';
import 'my_ads_state.dart';

class MyAdsBloc extends Bloc<MyAdsEvent, MyAdsState> {
  final MyAdsRepository repository;

  MyAdsBloc({required this.repository}) : super(MyAdsInitial()) {
    on<GetMyAdsRequested>(_onGetMyAdsRequested);
    on<DuplicateAdRequested>(_onDuplicateAdRequested);
    on<DeleteAdRequested>(_onDeleteAdRequested);
    on<RemoveAdLocally>(_onRemoveAdLocally);
  }

  bool _isSuccessfulResponse(dynamic response) {
    if (response is Map) {
      if (response['success'] == true ||
          response['success']?.toString().toLowerCase() == 'true') {
        return true;
      }
      if (response['status'] == true ||
          response['status']?.toString().toLowerCase() == 'success' ||
          response['status'] == 200) {
        return true;
      }
      if (response.containsKey('error') ||
          response['success'] == false ||
          response['status'] == false) {
        return false;
      }
      return true;
    }
    return response != null;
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
        emit(MyAdsLoaded(ads: response.ads, overview: response.overview));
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

  Future<void> _onDeleteAdRequested(
    DeleteAdRequested event,
    Emitter<MyAdsState> emit,
  ) async {
    final currentState = state;
    List<MyAdModel> previousAds = [];
    MyAdsOverview? currentOverview;

    if (currentState is MyAdsLoaded) {
      previousAds = currentState.ads;
      currentOverview = currentState.overview;
      // Real-time optimistic update: immediately remove from current list
      final updatedAds =
          currentState.ads.where((ad) => ad.id != event.adId).toList();
      emit(MyAdsLoaded(ads: updatedAds, overview: currentOverview));
    }

    try {
      final response = await repository.deleteAd(event.adId);
      final bool isSuccess = _isSuccessfulResponse(response);

      if (isSuccess) {
        // Sync with backend in background
        final freshResponse = await repository.fetchMyAds();
        if (freshResponse.success) {
          emit(MyAdsLoaded(
            ads: freshResponse.ads,
            overview: freshResponse.overview,
          ));
        }
      } else {
        // Rollback if server rejected
        if (previousAds.isNotEmpty) {
          emit(MyAdsLoaded(ads: previousAds, overview: currentOverview));
        }
        final message = (response is Map)
            ? (response['message'] ?? response['msg'] ?? 'Failed to delete ad')
            : 'Failed to delete ad';
        emit(MyAdsFailure(message: message.toString()));
      }
    } catch (e) {
      // Rollback if network/server error
      if (previousAds.isNotEmpty) {
        emit(MyAdsLoaded(ads: previousAds, overview: currentOverview));
      }
      emit(MyAdsFailure(message: e.toString()));
    }
  }

  void _onRemoveAdLocally(
    RemoveAdLocally event,
    Emitter<MyAdsState> emit,
  ) {
    if (state is MyAdsLoaded) {
      final current = state as MyAdsLoaded;
      final updatedAds =
          current.ads.where((ad) => ad.id != event.adId).toList();
      emit(MyAdsLoaded(ads: updatedAds, overview: current.overview));
    }
  }
}
