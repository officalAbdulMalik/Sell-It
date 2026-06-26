import 'package:cell_it/features/my_ads/data/repository/my_ads_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'edit_ad_event.dart';
import 'edit_ad_state.dart';

class EditAdBloc extends Bloc<EditAdEvent, EditAdState> {
  final MyAdsRepository repository;

  EditAdBloc({required this.repository}) : super(EditAdInitial()) {
    on<EditAdSubmitted>(_onEditAdSubmitted);
  }

  Future<void> _onEditAdSubmitted(
    EditAdSubmitted event,
    Emitter<EditAdState> emit,
  ) async {
    try {
      emit(EditAdLoading());
      
      final response = await repository.editAd(event.adId, event.data);
      print('Edit Ad API Response: $response');
      
      if (response['success'] == true) {
        emit(EditAdSuccess(response['message'] ?? 'Ad updated successfully'));
      } else {
        emit(EditAdFailure(response['message'] ?? 'Failed to update ad'));
      }
    } catch (e) {
      emit(EditAdFailure(e.toString()));
    }
  }
}
