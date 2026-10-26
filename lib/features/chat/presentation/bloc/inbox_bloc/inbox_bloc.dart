import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/chat/data/models/chat_inbox_model.dart';
import 'inbox_event.dart';
import 'inbox_state.dart';

class InboxBloc extends Bloc<InboxEvent, InboxState> {
  InboxBloc() : super(InboxInitial()) {
    on<GetInboxRequested>(_onGetInboxRequested);
    on<DeleteInboxRoomRequested>(_onDeleteInboxRoom);
    on<ClearInbox>((_, emit) => emit(InboxInitial()));
  }

  void _onDeleteInboxRoom(
    DeleteInboxRoomRequested event,
    Emitter<InboxState> emit,
  ) {
    if (state is InboxLoaded) {
      final currentList = (state as InboxLoaded).inboxList;
      final updatedList = currentList
          .where((chat) => chat.id != event.roomId && chat.adId != event.roomId)
          .toList();
      emit(InboxLoaded(inboxList: updatedList));
    }
  }

  Future<void> _onGetInboxRequested(
    GetInboxRequested event,
    Emitter<InboxState> emit,
  ) async {
    if (!event.isSilent) {
      emit(InboxLoading());
    }
    try {
      final token = TokenManager.instance.getToken() ?? '';

      String url = '${ApiUrl.getInbox}?filter=${event.filter}';
      if (event.searchQuery.isNotEmpty) {
        url += '&search=${Uri.encodeQueryComponent(event.searchQuery)}';
      }
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      final jsonMap = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonMap['success'] == true) {
        final dataList = jsonMap['data'] as List<dynamic>? ?? [];
        final rawList = dataList
            .map((e) => ChatInboxModel.fromJson(e))
            .toList();
        final inboxList = rawList
            .where((chat) => chat.lastMessage.trim().isNotEmpty)
            .toList();
        emit(InboxLoaded(inboxList: inboxList));
      } else {
        final errorMsg = jsonMap['message'] ?? 'Failed to fetch inbox';
        emit(InboxFailure(message: errorMsg));
      }
    } catch (e) {
      emit(InboxFailure(message: e.toString()));
    }
  }
}
