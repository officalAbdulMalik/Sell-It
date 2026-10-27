import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/chat_bot/data/repository/chat_bot_repository.dart';
import 'package:cell_it/features/chat_bot/presentation/bloc/chat_bot_event.dart';
import 'package:cell_it/features/chat_bot/presentation/bloc/chat_bot_state.dart';
import 'package:cell_it/features/chat_bot/data/models/chat_bot_message_model.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class ChatBotBloc extends Bloc<ChatBotEvent, ChatBotState> {
  final ChatBotRepository _repository;

  ChatBotBloc({required ChatBotRepository repository})
    : _repository = repository,
      super(const ChatBotState()) {
    on<FetchChatBotHistory>(_onFetchHistory);
    on<SendChatBotMessage>(_onSendMessage);
  }

  Future<void> _onFetchHistory(
    FetchChatBotHistory event,
    Emitter<ChatBotState> emit,
  ) async {
    emit(state.copyWith(status: ChatBotStatus.loading));
    try {
      final messages = await _repository.fetchChatHistory().timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw Exception(AppLocale.tr.chatHistoryTimeout);
        },
      );
      emit(state.copyWith(status: ChatBotStatus.success, messages: messages));
    } catch (e) {
      emit(
        state.copyWith(
          status: ChatBotStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onSendMessage(
    SendChatBotMessage event,
    Emitter<ChatBotState> emit,
  ) async {
    if (event.message.trim().isEmpty) return;

    // Optimistically add user message
    final userMessage = ChatBotMessageModel(
      id: DateTime.now().toString(),
      role: 'user',
      content: event.message,
      createdAt: DateTime.now(),
    );

    // Create a new list and insert at index 0 (newest first)
    final List<ChatBotMessageModel> currentMessages = List.from(state.messages);
    currentMessages.insert(0, userMessage);

    emit(state.copyWith(messages: currentMessages, isSending: true));

    try {
      final reply = await _repository
          .askQuestion(event.message)
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw Exception(AppLocale.tr.aiTooSlow);
            },
          );

      if (reply.isNotEmpty) {
        final botMessage = ChatBotMessageModel(
          id: DateTime.now().toString(),
          role: 'assistant',
          content: reply,
          createdAt: DateTime.now(),
        );
        final List<ChatBotMessageModel> updatedMessages = List.from(
          state.messages,
        );
        updatedMessages.insert(0, botMessage);

        emit(state.copyWith(messages: updatedMessages, isSending: false));
      } else {
        // Handle empty data return gracefully (S.No 4)
        final botMessage = ChatBotMessageModel(
          id: DateTime.now().toString(),
          role: 'assistant',
          content: AppLocale.tr.aiEmptyResponse,
          createdAt: DateTime.now(),
        );
        final List<ChatBotMessageModel> updatedMessages = List.from(
          state.messages,
        );
        updatedMessages.insert(0, botMessage);
        emit(state.copyWith(messages: updatedMessages, isSending: false));
      }
    } catch (e) {
      // Handle timeout error by showing it as a bot response
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      final botMessage = ChatBotMessageModel(
        id: DateTime.now().toString(),
        role: 'assistant',
        content: errorMessage,
        createdAt: DateTime.now(),
      );
      final List<ChatBotMessageModel> updatedMessages = List.from(
        state.messages,
      );
      updatedMessages.insert(0, botMessage);

      emit(state.copyWith(messages: updatedMessages, isSending: false));
    }
  }
}
