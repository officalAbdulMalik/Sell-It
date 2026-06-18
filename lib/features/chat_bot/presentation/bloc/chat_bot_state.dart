import 'package:equatable/equatable.dart';
import 'package:cell_it/features/chat_bot/data/models/chat_bot_message_model.dart';

enum ChatBotStatus { initial, loading, success, failure }

class ChatBotState extends Equatable {
  final ChatBotStatus status;
  final List<ChatBotMessageModel> messages;
  final String errorMessage;
  final bool isSending;

  const ChatBotState({
    this.status = ChatBotStatus.initial,
    this.messages = const [],
    this.errorMessage = '',
    this.isSending = false,
  });

  ChatBotState copyWith({
    ChatBotStatus? status,
    List<ChatBotMessageModel>? messages,
    String? errorMessage,
    bool? isSending,
  }) {
    return ChatBotState(
      status: status ?? this.status,
      messages: messages ?? this.messages,
      errorMessage: errorMessage ?? this.errorMessage,
      isSending: isSending ?? this.isSending,
    );
  }

  @override
  List<Object?> get props => [status, messages, errorMessage, isSending];
}
