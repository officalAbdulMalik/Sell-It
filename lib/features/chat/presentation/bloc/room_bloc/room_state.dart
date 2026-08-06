import 'package:cell_it/features/chat/data/models/chat_message_model.dart';

abstract class RoomState {}

class RoomInitial extends RoomState {}

class RoomLoading extends RoomState {}

class RoomLoaded extends RoomState {
  final List<ChatMessageModel> messages;
  final String roomId;
  final String adId;
  final bool isSending;
  final bool isActionLoading;
  final Set<String> deletingMessageIds;
  final bool isBlocked;
  final bool isOnline;
  final String? lastSeen;
  final String? otherUserId;

  RoomLoaded({
    required this.messages,
    required this.roomId,
    required this.adId,
    this.isSending = false,
    this.isActionLoading = false,
    this.deletingMessageIds = const {},
    this.isBlocked = false,
    this.isOnline = false,
    this.lastSeen,
    this.otherUserId,
  });

  RoomLoaded copyWith({
    List<ChatMessageModel>? messages,
    String? roomId,
    String? adId,
    bool? isSending,
    bool? isActionLoading,
    Set<String>? deletingMessageIds,
    bool? isBlocked,
    bool? isOnline,
    String? lastSeen,
    String? otherUserId,
  }) {
    return RoomLoaded(
      messages: messages ?? this.messages,
      roomId: roomId ?? this.roomId,
      adId: adId ?? this.adId,
      isSending: isSending ?? this.isSending,
      isActionLoading: isActionLoading ?? this.isActionLoading,
      deletingMessageIds: deletingMessageIds ?? this.deletingMessageIds,
      isBlocked: isBlocked ?? this.isBlocked,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      otherUserId: otherUserId ?? this.otherUserId,
    );
  }
}

class RoomFailure extends RoomState {
  final String message;
  RoomFailure({required this.message});
}
