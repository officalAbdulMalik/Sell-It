import 'package:cell_it/features/chat/data/models/chat_message_model.dart';

abstract class RoomState {}

class RoomInitial extends RoomState {}

class RoomLoading extends RoomState {}

class RoomLoaded extends RoomState {
  final List<ChatMessageModel> messages;
  final String roomId;
  final String adId;

  RoomLoaded({
    required this.messages,
    required this.roomId,
    required this.adId,
  });

  RoomLoaded copyWith({
    List<ChatMessageModel>? messages,
    String? roomId,
    String? adId,
  }) {
    return RoomLoaded(
      messages: messages ?? this.messages,
      roomId: roomId ?? this.roomId,
      adId: adId ?? this.adId,
    );
  }
}

class RoomFailure extends RoomState {
  final String message;
  RoomFailure({required this.message});
}
