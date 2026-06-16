import 'package:cell_it/features/chat/data/models/chat_message_model.dart';

abstract class RoomState {}

class RoomInitial extends RoomState {}

class RoomLoading extends RoomState {}

class RoomLoaded extends RoomState {
  final List<ChatMessageModel> messages;
  final String roomId;
  final String adId;
  final bool isSending;

  RoomLoaded({
    required this.messages,
    required this.roomId,
    required this.adId,
    this.isSending = false,
  });

  RoomLoaded copyWith({
    List<ChatMessageModel>? messages,
    String? roomId,
    String? adId,
    bool? isSending,
  }) {
    return RoomLoaded(
      messages: messages ?? this.messages,
      roomId: roomId ?? this.roomId,
      adId: adId ?? this.adId,
      isSending: isSending ?? this.isSending,
    );
  }
}

class RoomFailure extends RoomState {
  final String message;
  RoomFailure({required this.message});
}
