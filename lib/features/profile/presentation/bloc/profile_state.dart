import 'package:equatable/equatable.dart';
import 'package:cell_it/features/profile/data/models/profile_model.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final ProfileDataModel profileData;

  const ProfileLoaded(this.profileData);

  @override
  List<Object?> get props => [profileData];
}

class ProfileError extends ProfileState {
  final String message;

  const ProfileError(this.message);

  @override
  List<Object?> get props => [message];
}

class ProfileUpdating extends ProfileState {}

class ProfileUpdateSuccess extends ProfileState {}

class ProfileChangePasswordLoading extends ProfileState {}

class ProfileChangePasswordSuccess extends ProfileState {
  final String message;

  const ProfileChangePasswordSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class ProfileChangePasswordError extends ProfileState {
  final String message;

  const ProfileChangePasswordError(this.message);

  @override
  List<Object?> get props => [message];
}

class ProfileDeleteAccountLoading extends ProfileState {}

class ProfileDeleteAccountSuccess extends ProfileState {}

class ProfileDeleteAccountError extends ProfileState {
  final String message;

  const ProfileDeleteAccountError(this.message);

  @override
  List<Object?> get props => [message];
}
