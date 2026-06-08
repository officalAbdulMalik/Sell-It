import 'package:cell_it/features/chat/data/models/chat_message_model.dart';

abstract class RoomEvent {}

class InitRoomRequested extends RoomEvent {
  final String adId;
  InitRoomRequested({required this.adId});
}

class LoadRoomHistory extends RoomEvent {
  final String roomId;
  LoadRoomHistory({required this.roomId});
}

class SendMessageRequested extends RoomEvent {
  final String message;
  SendMessageRequested({required this.message});
}

class MessageReceived extends RoomEvent {
  final ChatMessageModel message;
  MessageReceived({required this.message});
}

class CloseRoom extends RoomEvent {}
