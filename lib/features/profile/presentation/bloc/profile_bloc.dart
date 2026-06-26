import 'dart:convert';
import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/features/profile/data/models/profile_model.dart';
import 'package:bloc/bloc.dart';
import 'package:cell_it/features/profile/data/repository/profile_repository.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository _profileRepository;

  ProfileBloc(this._profileRepository) : super(ProfileInitial()) {
    on<FetchUserProfileEvent>(_onFetchUserProfile);
    on<UpdateUserProfileEvent>(_onUpdateUserProfile);
  }

  Future<void> _onFetchUserProfile(
    FetchUserProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    // 1. Try to load cached data first
    final cachedDataStr = SharedPref.instance.getUser();
    if (cachedDataStr != null && cachedDataStr.isNotEmpty) {
      try {
        final Map<String, dynamic> jsonData = jsonDecode(cachedDataStr);
        final cachedProfile = ProfileDataModel.fromJson(jsonData);
        emit(ProfileLoaded(cachedProfile));
      } catch (e) {
        // ignore cache error
      }
    } else {
      emit(ProfileLoading());
    }

    try {
      final response = await _profileRepository.fetchUserProfile();
      if (response.success == true && response.data != null) {
        // Cache the newly fetched profile data
        await SharedPref.instance.saveUser(jsonEncode(response.data!.toJson()));
        emit(ProfileLoaded(response.data!));
      } else if (state is! ProfileLoaded) {
        emit(ProfileError('Failed to load profile data'));
      }
    } catch (e) {
      if (state is! ProfileLoaded) {
        emit(ProfileError(e.toString()));
      }
    }
  }

  Future<void> _onUpdateUserProfile(
    UpdateUserProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileUpdating());
    try {
      final response = await _profileRepository.updateUserProfile(event.data);
      if (response['success'] == true) {
        emit(ProfileUpdateSuccess());
        add(FetchUserProfileEvent()); // refresh the profile data
      } else {
        emit(ProfileError(response['message'] ?? 'Failed to update profile'));
      }
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }
}
