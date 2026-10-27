import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/data/repository/my_ads_repository.dart';
import 'my_ads_event.dart';
import 'my_ads_state.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class MyAdsBloc extends Bloc<MyAdsEvent, MyAdsState> {
  final MyAdsRepository repository;

  MyAdsBloc({required this.repository}) : super(MyAdsInitial()) {
    on<GetMyAdsRequested>(_onGetMyAdsRequested);
    on<DuplicateAdRequested>(_onDuplicateAdRequested);
    on<DeleteAdRequested>(_onDeleteAdRequested);
    on<RemoveAdLocally>(_onRemoveAdLocally);
    on<MarkAdSoldLocally>(_onMarkAdSoldLocally);
    on<UpdateAdStatusLocally>(_onUpdateAdStatusLocally);
    on<MarkAdSoldRequested>(_onMarkAdSoldRequested);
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
    // Guests have no ads; don't call the API (it would only fail with
    // "no authorization token" and leave that error on screen).
    if (!TokenManager.instance.hasToken()) {
      emit(MyAdsInitial());
      return;
    }

    // Show the loader unless a non-empty list is already on screen
    // (e.g. a previous failure must not linger while refetching).
    final currentState = state;
    if (currentState is! MyAdsLoaded || currentState.ads.isEmpty) {
      emit(MyAdsLoading());
    }

    try {
      final response = await repository.fetchMyAds();
      if (response.success) {
        emit(MyAdsLoaded(ads: response.ads, overview: response.overview));
      } else {
        emit(MyAdsFailure(message: AppLocale.tr.failedToFetchAds));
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
  ) {
    return _runOptimisticAction(
      emit,
      applyLocally: (ads) => ads.where((ad) => ad.id != event.adId).toList(),
      request: () => repository.deleteAd(event.adId),
      fallbackError: AppLocale.tr.failedToDeleteAd,
    );
  }

  /// Applies [applyLocally] to the list right away, then calls [request].
  /// On success the list is re-synced from the server; on failure it is
  /// rolled back and a [MyAdsActionFailure] keeps the list visible while the
  /// UI shows the error.
  Future<void> _runOptimisticAction(
    Emitter<MyAdsState> emit, {
    required List<MyAdModel> Function(List<MyAdModel> ads) applyLocally,
    required Future<dynamic> Function() request,
    required String fallbackError,
  }) async {
    final previous = state is MyAdsLoaded ? state as MyAdsLoaded : null;
    if (previous != null) {
      emit(
        MyAdsLoaded(
          ads: applyLocally(previous.ads),
          overview: previous.overview,
        ),
      );
    }

    String message;
    try {
      final response = await request();
      if (_isSuccessfulResponse(response)) {
        final fresh = await repository.fetchMyAds();
        if (fresh.success) {
          emit(MyAdsLoaded(ads: fresh.ads, overview: fresh.overview));
        }
        return;
      }
      message =
          ((response is Map)
                  ? (response['message'] ?? response['msg'] ?? fallbackError)
                  : fallbackError)
              .toString();
    } catch (e) {
      message = e.toString();
    }

    emit(
      previous != null
          ? MyAdsActionFailure(
              ads: previous.ads,
              overview: previous.overview,
              message: message,
            )
          : MyAdsFailure(message: message),
    );
  }

  void _onRemoveAdLocally(RemoveAdLocally event, Emitter<MyAdsState> emit) {
    if (state is MyAdsLoaded) {
      final current = state as MyAdsLoaded;
      final updatedAds = current.ads
          .where((ad) => ad.id != event.adId)
          .toList();
      emit(MyAdsLoaded(ads: updatedAds, overview: current.overview));
    }
  }

  void _onMarkAdSoldLocally(MarkAdSoldLocally event, Emitter<MyAdsState> emit) {
    if (state is MyAdsLoaded) {
      final current = state as MyAdsLoaded;
      final updatedAds = current.ads.map((ad) {
        if (ad.id == event.adId) {
          return ad.copyWith(status: 'sold');
        }
        return ad;
      }).toList();
      emit(MyAdsLoaded(ads: updatedAds, overview: current.overview));
    }
  }

  void _onUpdateAdStatusLocally(
    UpdateAdStatusLocally event,
    Emitter<MyAdsState> emit,
  ) {
    if (state is MyAdsLoaded) {
      final current = state as MyAdsLoaded;
      final updatedAds = current.ads.map((ad) {
        if (ad.id == event.adId) {
          return ad.copyWith(status: event.status);
        }
        return ad;
      }).toList();
      emit(MyAdsLoaded(ads: updatedAds, overview: current.overview));
    }
  }

  Future<void> _onMarkAdSoldRequested(
    MarkAdSoldRequested event,
    Emitter<MyAdsState> emit,
  ) {
    return _runOptimisticAction(
      emit,
      applyLocally: (ads) => ads
          .map((ad) => ad.id == event.adId ? ad.copyWith(status: 'sold') : ad)
          .toList(),
      request: () => repository.markAdSold(event.adId),
      fallbackError: AppLocale.tr.failedToMarkSold,
    );
  }
}
