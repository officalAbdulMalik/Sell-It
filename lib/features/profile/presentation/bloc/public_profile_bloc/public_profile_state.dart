import 'package:equatable/equatable.dart';
import 'package:cell_it/features/profile/data/models/public_profile_model.dart';

abstract class PublicProfileState extends Equatable {
  const PublicProfileState();

  @override
  List<Object?> get props => [];
}

class PublicProfileInitial extends PublicProfileState {}

class PublicProfileLoading extends PublicProfileState {}

class PublicProfileLoaded extends PublicProfileState {
  final PublicProfileData profileData;

  const PublicProfileLoaded(this.profileData);

  @override
  List<Object?> get props => [profileData];
}

class PublicProfileError extends PublicProfileState {
  final String message;

  const PublicProfileError(this.message);

  @override
  List<Object?> get props => [message];
}
