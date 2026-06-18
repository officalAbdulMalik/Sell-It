import 'package:equatable/equatable.dart';

abstract class ChatBotEvent extends Equatable {
  const ChatBotEvent();

  @override
  List<Object?> get props => [];
}

class FetchChatBotHistory extends ChatBotEvent {}

class SendChatBotMessage extends ChatBotEvent {
  final String message;

  const SendChatBotMessage(this.message);

  @override
  List<Object?> get props => [message];
}
