import 'package:cell_it/features/my_ads/data/repository/my_ads_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/edit_ad/edit_ad_event.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/edit_ad/edit_ad_state.dart';
import 'package:cell_it/core/localization/app_locale.dart';

export 'package:cell_it/features/my_ads/presentation/bloc/edit_ad/edit_ad_event.dart';
export 'package:cell_it/features/my_ads/presentation/bloc/edit_ad/edit_ad_state.dart';

class EditAdBloc extends Bloc<EditAdEvent, EditAdState> {
  final MyAdsRepository repository;

  EditAdBloc({required this.repository}) : super(EditAdInitial()) {
    on<EditAdSubmitted>(_onEditAdSubmitted);
    on<ResetEditAdState>((event, emit) => emit(EditAdInitial()));
  }

  Future<void> _onEditAdSubmitted(
    EditAdSubmitted event,
    Emitter<EditAdState> emit,
  ) async {
    try {
      emit(EditAdLoading());

      print('=== EDIT_AD_SUBMIT === adId: ${event.adId}');
      print('=== EDIT_AD_SUBMIT === data: ${event.data}');

      // /listing/:adId returns the updated listing object directly — no
      // {success, message} wrapper — so reaching here without an exception
      // (patchApiAuthorizedWithBody throws on 4xx/5xx) is success.
      final response = await repository.editAd(event.adId, event.data);

      // Logged separately, short and un-truncated: the full response dump
      // is a huge nested map and logcat/IDE consoles cut it off well before
      // reaching media/thumbnail, which is exactly the field we need to see.
      if (response is Map) {
        print(
          '=== EDIT_AD_SUBMIT_RESPONSE_THUMBNAIL === '
          'thumbnail: ${response['thumbnail']}, '
          'media: ${response['media']}',
        );
      } else {
        print(
          '=== EDIT_AD_SUBMIT_RESPONSE === response is not a Map: $response',
        );
      }

      emit(EditAdSuccess(AppLocale.tr.adUpdatedSuccess));
    } catch (e) {
      print('=== EDIT_AD_SUBMIT_EXCEPTION === $e');
      emit(EditAdFailure(e.toString()));
    }
  }
}
