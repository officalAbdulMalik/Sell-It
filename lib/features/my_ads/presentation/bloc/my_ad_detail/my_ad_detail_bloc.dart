import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/my_ads/data/repository/my_ads_repository.dart';
import 'my_ad_detail_event.dart';
import 'my_ad_detail_state.dart';

class MyAdDetailBloc extends Bloc<MyAdDetailEvent, MyAdDetailState> {
  final MyAdsRepository repository;

  MyAdDetailBloc({required this.repository}) : super(MyAdDetailInitial()) {
    on<FetchMyAdDetail>(_onFetchMyAdDetail);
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
}
