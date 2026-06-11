import 'package:equatable/equatable.dart';

abstract class CreateRoomEvent extends Equatable {
  const CreateRoomEvent();

  @override
  List<Object?> get props => [];
}

class CreateRoomRequested extends CreateRoomEvent {
  final String adId;

  const CreateRoomRequested({required this.adId});

  @override
  List<Object?> get props => [adId];
}
