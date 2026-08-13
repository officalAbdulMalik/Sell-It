import 'package:cell_it/features/chat/data/models/chat_message_model.dart';

abstract class RoomEvent {}

class InitRoomRequested extends RoomEvent {
  final String adId;
  final String? roomId;
  final String? otherUserId;
  InitRoomRequested({required this.adId, this.roomId, this.otherUserId});
}

class LoadRoomHistory extends RoomEvent {
  final String roomId;
  final String? otherUserId;
  LoadRoomHistory({required this.roomId, this.otherUserId});
}

class SendMessageRequested extends RoomEvent {
  final String message;
  SendMessageRequested({required this.message});
}

class SendMediaMessageRequested extends RoomEvent {
  final String filePath;
  final String messageType;
  SendMediaMessageRequested({required this.filePath, required this.messageType});
}

class SendLocationRequested extends RoomEvent {
  final double latitude;
  final double longitude;
  SendLocationRequested({required this.latitude, required this.longitude});
}

class MessageReceived extends RoomEvent {
  final ChatMessageModel message;
  MessageReceived({required this.message});
}

class CloseRoom extends RoomEvent {}

class MessageBlockedEvent extends RoomEvent {
  final String reason;
  MessageBlockedEvent({required this.reason});
}

class UserBlockedEvent extends RoomEvent {
  final String blockedByUserId;
  UserBlockedEvent({required this.blockedByUserId});
}

class UserUnblockedEvent extends RoomEvent {
  final String unblockedByUserId;
  UserUnblockedEvent({required this.unblockedByUserId});
}

class ClearToastMessage extends RoomEvent {}

class SendOfferRequested extends RoomEvent {
  final String amount;
  final String originalPrice;
  final String percentage;
  final Function(bool success)? onComplete;
  SendOfferRequested({
    required this.amount,
    required this.originalPrice,
    required this.percentage,
    this.onComplete,
  });
}

class DeleteRoomRequested extends RoomEvent {
  final String roomId;
  final Function(bool success)? onComplete;
  DeleteRoomRequested({required this.roomId, this.onComplete});
}

class BlockUserRequested extends RoomEvent {
  final String userIdToBlock;
  final Function(bool success)? onComplete;
  BlockUserRequested({required this.userIdToBlock, this.onComplete});
}

class UnblockUserRequested extends RoomEvent {
  final String userIdToUnblock;
  final Function(bool success)? onComplete;
  UnblockUserRequested({required this.userIdToUnblock, this.onComplete});
}

class OnlineUsersListReceived extends RoomEvent {
  final List<String> onlineUserIds;
  OnlineUsersListReceived({required this.onlineUserIds});
}

class UserStatusChanged extends RoomEvent {
  final String userId;
  final bool isOnline;
  final String? lastSeen;
  UserStatusChanged({required this.userId, required this.isOnline, this.lastSeen});
}
class DeleteSingleMessageRequested extends RoomEvent {
  final String messageId;
  final Function(bool success)? onComplete;
  DeleteSingleMessageRequested({required this.messageId, this.onComplete});
}
