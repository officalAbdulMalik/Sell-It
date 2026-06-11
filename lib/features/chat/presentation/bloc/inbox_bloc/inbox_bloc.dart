// import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
// import 'package:cell_it/core/constants/api_url.dart';
// import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/chat/data/models/chat_inbox_model.dart';
import 'inbox_event.dart';
import 'inbox_state.dart';

class InboxBloc extends Bloc<InboxEvent, InboxState> {
  InboxBloc() : super(InboxInitial()) {
    on<GetInboxRequested>(_onGetInboxRequested);
  }

  Future<void> _onGetInboxRequested(
    GetInboxRequested event,
    Emitter<InboxState> emit,
  ) async {
    emit(InboxLoading());
    try {
      // API call commented out for local UI testing
      /*
      final token = TokenManager.instance.getToken() ?? '';
      
      final response = await http.get(
        Uri.parse(ApiUrl.getInbox),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      final jsonMap = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonMap['success'] == true) {
        final dataList = jsonMap['data'] as List<dynamic>? ?? [];
        final inboxList = dataList.map((e) => ChatInboxModel.fromJson(e)).toList();
        emit(InboxLoaded(inboxList: inboxList));
      } else {
        final errorMsg = jsonMap['message'] ?? 'Failed to fetch inbox';
        emit(InboxFailure(message: errorMsg));
      }
      */

      // Mock Response for Local Testing
      await Future.delayed(const Duration(milliseconds: 800));
      final List<ChatInboxModel> inboxList = [
        ChatInboxModel(
          id: 'room-1',
          adId: 'ad-1',
          suggestedTitle: 'iPhone 15 Pro Max',
          sellerId: 'other',
          buyerId: 'me',
          lastMessage: 'Yes, it is! I can ship it today.',
          lastMessageTime: DateTime.now().subtract(const Duration(minutes: 5)).toIso8601String(),
          createdAt: DateTime.now().toIso8601String(),
          updatedAt: DateTime.now().toIso8601String(),
        ),
        ChatInboxModel(
          id: 'room-2',
          adId: 'ad-2',
          suggestedTitle: 'Sony WH-1000XM4',
          sellerId: 'other',
          buyerId: 'me',
          lastMessage: 'Can you deliver to Peshawar?',
          lastMessageTime: DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
          createdAt: DateTime.now().toIso8601String(),
          updatedAt: DateTime.now().toIso8601String(),
        ),
      ];
      emit(InboxLoaded(inboxList: inboxList));
    } catch (e) {
      emit(InboxFailure(message: e.toString()));
    }
  }
}
