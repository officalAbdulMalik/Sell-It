import 'package:cell_it/features/chat/data/models/chat_message_model.dart';

abstract class RoomEvent {}

class InitRoomRequested extends RoomEvent {
  final String adId;
  final String? roomId;
  InitRoomRequested({required this.adId, this.roomId});
}

class LoadRoomHistory extends RoomEvent {
  final String roomId;
  LoadRoomHistory({required this.roomId});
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

class MessageReceived extends RoomEvent {
  final ChatMessageModel message;
  MessageReceived({required this.message});
}

class CloseRoom extends RoomEvent {}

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

class DeleteSingleMessageRequested extends RoomEvent {
  final String messageId;
  final Function(bool success)? onComplete;
  DeleteSingleMessageRequested({required this.messageId, this.onComplete});
}
