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
      if (response.success && response.data != null) {
        emit(MyAdDetailLoaded(detail: response));
      } else {
        emit(const MyAdDetailError(message: 'Failed to fetch ad details.'));
      }
    } catch (e) {
      emit(MyAdDetailError(message: e.toString()));
    }
  }

  Future<void> _onMarkAdSold(
    MarkAdSoldEvent event,
    Emitter<MyAdDetailState> emit,
  ) async {
    emit(MyAdDetailActionLoading());
    try {
      final response = await repository.markAdSold(event.adId);
      if (response['success'] == true) {
        emit(
          MyAdDetailActionSuccess(response['message'] ?? 'Ad marked as sold'),
        );
        add(FetchMyAdDetail(event.adId)); // refresh data
      } else {
        emit(
          MyAdDetailActionError(
            response['message'] ?? 'Failed to mark ad as sold',
          ),
        );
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
      if (response['success'] == true) {
        emit(MyAdDetailActionSuccess(response['message'] ?? 'Ad paused'));
        add(FetchMyAdDetail(event.adId));
      } else {
        emit(
          MyAdDetailActionError(response['message'] ?? 'Failed to pause ad'),
        );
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
      if (response['success'] == true) {
        emit(MyAdDetailActionSuccess(response['message'] ?? 'Ad reactivated'));
        add(FetchMyAdDetail(event.adId));
      } else {
        emit(
          MyAdDetailActionError(
            response['message'] ?? 'Failed to reactivate ad',
          ),
        );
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
      if (response['success'] == true) {
        emit(MyAdDetailActionSuccess(response['message'] ?? 'Ad deleted'));
      } else {
        emit(
          MyAdDetailActionError(response['message'] ?? 'Failed to delete ad'),
        );
      }
    } catch (e) {
      emit(MyAdDetailActionError(e.toString()));
    }
  }
}
