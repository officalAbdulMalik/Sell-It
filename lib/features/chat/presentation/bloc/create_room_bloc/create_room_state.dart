import 'package:equatable/equatable.dart';

abstract class CreateRoomState extends Equatable {
  const CreateRoomState();

  @override
  List<Object?> get props => [];
}

class CreateRoomInitial extends CreateRoomState {}

class CreateRoomLoading extends CreateRoomState {}

class CreateRoomSuccess extends CreateRoomState {
  final String roomId;
  final String adId;

  const CreateRoomSuccess({
    required this.roomId,
    required this.adId,
  });

  @override
  List<Object?> get props => [roomId, adId];
}

class CreateRoomFailure extends CreateRoomState {
  final String message;
  final bool isUnauthorized;

  const CreateRoomFailure({
    required this.message,
    this.isUnauthorized = false,
  });

  @override
  List<Object?> get props => [message, isUnauthorized];
}
