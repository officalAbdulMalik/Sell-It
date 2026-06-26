import 'package:equatable/equatable.dart';

abstract class PublicProfileEvent extends Equatable {
  const PublicProfileEvent();

  @override
  List<Object?> get props => [];
}

class FetchPublicProfileEvent extends PublicProfileEvent {
  final String userId;

  const FetchPublicProfileEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}
