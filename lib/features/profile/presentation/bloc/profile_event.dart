import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class FetchUserProfileEvent extends ProfileEvent {}

class UpdateUserProfileEvent extends ProfileEvent {
  final Map<String, dynamic> data;

  const UpdateUserProfileEvent(this.data);

  @override
  List<Object?> get props => [data];
}
