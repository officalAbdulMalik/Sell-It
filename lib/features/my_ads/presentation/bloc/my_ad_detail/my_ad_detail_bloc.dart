import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/my_ads/data/repository/my_ads_repository.dart';
import 'my_ad_detail_event.dart';
import 'my_ad_detail_state.dart';

class MyAdDetailBloc extends Bloc<MyAdDetailEvent, MyAdDetailState> {
  final MyAdsRepository repository;

  MyAdDetailBloc({required this.repository}) : super(MyAdDetailInitial()) {
    on<FetchMyAdDetail>(_onFetchMyAdDetail);
    on<MarkAdSoldEvent>(_onMarkAdSold);
    on<PauseAdEvent>(_onPauseAd);
    on<ReactivateAdEvent>(_onReactivateAd);
    on<DeleteAdEvent>(_onDeleteAd);
    on<ResetMyAdDetail>((event, emit) => emit(MyAdDetailInitial()));
  }

  Future<void> _onFetchMyAdDetail(
    FetchMyAdDetail event,
    Emitter<MyAdDetailState> emit,
  ) async {
    emit(MyAdDetailLoading());
    try {
      final response = await repository.fetchAdDetail(event.adId);
      if (response.success &&
          (response.data != null ||
              response.analytics != null ||
              response.weeklyData.isNotEmpty)) {
        emit(MyAdDetailLoaded(detail: response));
      } else {
        emit(const MyAdDetailError(message: 'Failed to fetch ad details.'));
      }
    } catch (e) {
      emit(MyAdDetailError(message: e.toString()));
    }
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

  Future<void> _onMarkAdSold(
    MarkAdSoldEvent event,
    Emitter<MyAdDetailState> emit,
  ) async {
    emit(MyAdDetailActionLoading());
    try {
      final response = await repository.markAdSold(event.adId);
      if (_isSuccessfulResponse(response)) {
        final message = (response is Map)
            ? (response['message'] ?? response['msg'] ?? 'Ad marked as sold')
            : 'Ad marked as sold';
        emit(MyAdDetailActionSuccess(message.toString(), isSold: true));
        add(FetchMyAdDetail(event.adId)); // refresh data
      } else {
        final errorMsg = (response is Map)
            ? (response['message'] ??
                response['msg'] ??
                response['error'] ??
                'Failed to mark ad as sold')
            : 'Failed to mark ad as sold';
        emit(MyAdDetailActionError(errorMsg.toString()));
      }
    } catch (e) {
      emit(MyAdDetailActionError(e.toString()));
    }
  }

  Future<void> _onPauseAd(
    PauseAdEvent event,
    Emitter<MyAdDetailState> emit,
  ) async {
    emit(MyAdDetailActionLoading());
    try {
      final response = await repository.pauseAd(event.adId);
      if (_isSuccessfulResponse(response)) {
        final message = (response is Map)
            ? (response['message'] ?? response['msg'] ?? 'Ad paused')
            : 'Ad paused';
        emit(MyAdDetailActionSuccess(message.toString(), isPaused: true));
        add(FetchMyAdDetail(event.adId));
      } else {
        final errorMsg = (response is Map)
            ? (response['message'] ??
                response['msg'] ??
                response['error'] ??
                'Failed to pause ad')
            : 'Failed to pause ad';
        emit(MyAdDetailActionError(errorMsg.toString()));
      }
    } catch (e) {
      emit(MyAdDetailActionError(e.toString()));
    }
  }

  Future<void> _onReactivateAd(
    ReactivateAdEvent event,
    Emitter<MyAdDetailState> emit,
  ) async {
    emit(MyAdDetailActionLoading());
    try {
      final response = await repository.reactivateAd(event.adId);
      if (_isSuccessfulResponse(response)) {
        final message = (response is Map)
            ? (response['message'] ?? response['msg'] ?? 'Ad reactivated')
            : 'Ad reactivated';
        emit(MyAdDetailActionSuccess(message.toString(), isReactivated: true));
        add(FetchMyAdDetail(event.adId));
      } else {
        final errorMsg = (response is Map)
            ? (response['message'] ??
                response['msg'] ??
                response['error'] ??
                'Failed to reactivate ad')
            : 'Failed to reactivate ad';
        emit(MyAdDetailActionError(errorMsg.toString()));
      }
    } catch (e) {
      emit(MyAdDetailActionError(e.toString()));
    }
  }

  Future<void> _onDeleteAd(
    DeleteAdEvent event,
    Emitter<MyAdDetailState> emit,
  ) async {
    emit(MyAdDetailActionLoading());
    try {
      final response = await repository.deleteAd(event.adId);
      if (_isSuccessfulResponse(response)) {
        final message = (response is Map)
            ? (response['message'] ?? response['msg'] ?? 'Ad deleted')
            : 'Ad deleted';
        emit(MyAdDetailActionSuccess(message.toString(), isDeleted: true));
      } else {
        final errorMsg = (response is Map)
            ? (response['message'] ??
                response['msg'] ??
                response['error'] ??
                'Failed to delete ad')
            : 'Failed to delete ad';
        emit(MyAdDetailActionError(errorMsg.toString()));
      }
    } catch (e) {
      emit(MyAdDetailActionError(e.toString()));
    }
  }
}
