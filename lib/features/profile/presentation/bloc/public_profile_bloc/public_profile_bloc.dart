import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/profile/data/repository/profile_repository.dart';
import 'public_profile_event.dart';
import 'public_profile_state.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class PublicProfileBloc extends Bloc<PublicProfileEvent, PublicProfileState> {
  final ProfileRepository _profileRepository;

  PublicProfileBloc(this._profileRepository) : super(PublicProfileInitial()) {
    on<FetchPublicProfileEvent>(_onFetchPublicProfile);
  }

  Future<void> _onFetchPublicProfile(
    FetchPublicProfileEvent event,
    Emitter<PublicProfileState> emit,
  ) async {
    emit(PublicProfileLoading());
    try {
      final response = await _profileRepository.fetchPublicProfile(
        event.userId,
      );
      if (response.success == true && response.data != null) {
        emit(PublicProfileLoaded(response.data!));
      } else {
        emit(PublicProfileError(AppLocale.tr.failedToLoadPublicProfile));
      }
    } catch (e) {
      emit(PublicProfileError(e.toString()));
    }
  }
}
