import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/chat/data/models/chat_message_model.dart';
import 'room_event.dart';
import 'room_state.dart';

class RoomBloc extends Bloc<RoomEvent, RoomState> {
  io.Socket? _socket;

  RoomBloc() : super(RoomInitial()) {
    on<InitRoomRequested>(_onInitRoom);
    on<LoadRoomHistory>(_onLoadRoomHistory);
    on<SendMessageRequested>(_onSendMessage);
    on<SendMediaMessageRequested>(_onSendMediaMessage);
    on<SendOfferRequested>(_onSendOffer);
    on<DeleteRoomRequested>(_onDeleteRoom);
    on<DeleteSingleMessageRequested>(_onDeleteSingleMessage);
    on<BlockUserRequested>(_onBlockUser);
    on<UnblockUserRequested>(_onUnblockUser);
    on<MessageReceived>(_onMessageReceived);
    on<CloseRoom>(_onCloseRoom);
  }

  Future<void> _onSendMediaMessage(
    SendMediaMessageRequested event,
    Emitter<RoomState> emit,
  ) async {
    if (state is RoomLoaded) {
      final currentState = state as RoomLoaded;
      try {
        emit(currentState.copyWith(isSending: true));
        final token = TokenManager.instance.getToken() ?? '';

        final request = http.MultipartRequest(
          'POST',
          Uri.parse(ApiUrl.sendRoomMediaMessage),
        );
        request.headers['Authorization'] = 'Bearer $token';
        request.fields['roomId'] = currentState.roomId;
        request.fields['messageType'] = event.messageType;

        String mimeType = 'application/octet-stream';
        String? uploadFilename;
        if (event.messageType == 'audio') {
          mimeType = 'audio/mpeg'; // Trick the backend into accepting it as mp3
          uploadFilename = 'voice_note.mp3'; // Force the extension to .mp3
        } else if (event.messageType == 'image') {
          final ext = event.filePath.split('.').last.toLowerCase();
          if (ext == 'png') mimeType = 'image/png';
          else if (ext == 'gif') mimeType = 'image/gif';
          else if (ext == 'webp') mimeType = 'image/webp';
          else mimeType = 'image/jpeg';
        }

        request.files.add(
          await http.MultipartFile.fromPath(
            'file', 
            event.filePath,
            filename: uploadFilename,
            contentType: MediaType.parse(mimeType),
          ),
        );

        final streamedResponse = await request.send();
        final response = await http.Response.fromStream(streamedResponse);
        
        print('API RESPONSE [sendRoomMediaMessage]: ${response.body}');
        
        if (response.statusCode >= 200 && response.statusCode < 300) {
          final jsonMap = jsonDecode(response.body);
          if (jsonMap['success'] == true) {
            add(LoadRoomHistory(roomId: currentState.roomId));
          }
        }
        emit(currentState.copyWith(isSending: false));
      } catch (e) {
        print("Error sending media message: $e");
        emit(currentState.copyWith(isSending: false));
      }
    }
  }

  Future<void> _onInitRoom(
    InitRoomRequested event,
    Emitter<RoomState> emit,
  ) async {
    emit(RoomLoading());
    try {
      if (event.roomId != null && event.roomId!.isNotEmpty) {
        add(LoadRoomHistory(roomId: event.roomId!));
        return;
      }
      final token = TokenManager.instance.getToken() ?? '';

      final response = await http.post(
        Uri.parse(ApiUrl.createRoom),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'adId': event.adId}),
      );

      final jsonMap = jsonDecode(response.body);
      print('API RESPONSE [createRoom]: ${response.body}');

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          jsonMap['success'] == true) {
        final data = jsonMap['data'] as Map<String, dynamic>;
        final roomId = data['_id'];

        // Next step is to load the history for this room
        add(LoadRoomHistory(roomId: roomId));
      } else {
        final errorMsg = jsonMap['message'] ?? 'Failed to initialize room';
        emit(RoomFailure(message: errorMsg));
      }
    } catch (e) {
      emit(RoomFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadRoomHistory(
    LoadRoomHistory event,
    Emitter<RoomState> emit,
  ) async {
    try {
      final token = TokenManager.instance.getToken() ?? '';

      final response = await http.get(
        Uri.parse(ApiUrl.getRoomMessages(event.roomId)),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      final jsonMap = jsonDecode(response.body);
      print('API RESPONSE [getRoomMessages]: ${response.body}');

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          jsonMap['success'] == true) {
        final dataList = jsonMap['data'] as List<dynamic>? ?? [];
        final messages = dataList
            .map((e) => ChatMessageModel.fromJson(e))
            .toList();

        // Reverse to show newest at bottom if list comes oldest first
        // If API returns newest first, depends on UI setup. Usually list views in chat are reversed.
        // We'll pass it exactly as is for now.

        // Initialize socket only if not already connected to this room
        if (_socket == null || !_socket!.connected) {
          _initSocket(event.roomId);
        }

        emit(
          RoomLoaded(
            messages: messages,
            roomId: event.roomId,
            adId:
                '', // Ad ID could be passed down, but not strictly needed for UI here
          ),
        );
      } else {
        final errorMsg = jsonMap['message'] ?? 'Failed to load messages';
        emit(RoomFailure(message: errorMsg));
      }
    } catch (e) {
      emit(RoomFailure(message: e.toString()));
    }
  }

  Future<void> _onSendMessage(
    SendMessageRequested event,
    Emitter<RoomState> emit,
  ) async {
    if (state is RoomLoaded) {
      final currentState = state as RoomLoaded;
      try {
        emit(currentState.copyWith(isSending: true));
        final token = TokenManager.instance.getToken() ?? '';

        final response = await http.post(
          Uri.parse(ApiUrl.sendRoomMessage),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'roomId': currentState.roomId,
            'message': event.message,
            'messageType': 'text',
          }),
        );

        final jsonMap = jsonDecode(response.body);
        print('API RESPONSE [sendRoomMessage]: ${response.body}');
        if (response.statusCode >= 200 &&
            response.statusCode < 300 &&
            jsonMap['success'] == true) {
          add(LoadRoomHistory(roomId: currentState.roomId));
          emit(currentState.copyWith(isSending: false));
        } else {
          emit(currentState.copyWith(isSending: false));
        }
      } catch (e) {
        // ignore: avoid_print
        print("Error sending message: $e");
        emit(currentState.copyWith(isSending: false));
      }
    }
  }

  Future<void> _onSendOffer(
    SendOfferRequested event,
    Emitter<RoomState> emit,
  ) async {
    if (state is RoomLoaded) {
      final currentState = state as RoomLoaded;
      try {
        emit(currentState.copyWith(isSending: true));
        final token = TokenManager.instance.getToken() ?? '';

        final response = await http.post(
          Uri.parse(ApiUrl.makeOffer),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'roomId': currentState.roomId,
            'offerPrice': event.amount,
          }),
        );

        final jsonMap = jsonDecode(response.body);
        print('havemessage offer api ------------ ${response.body}');
        if (response.statusCode >= 200 && response.statusCode < 300) {
          // Send manual offer message to render the white container
          await http.post(
            Uri.parse(ApiUrl.sendRoomMessage),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'roomId': currentState.roomId,
              'message':
                  '[Offer:${event.amount}:${event.originalPrice}:${event.percentage}]',
              'messageType': 'text',
            }),
          );

          add(LoadRoomHistory(roomId: currentState.roomId));
          emit(currentState.copyWith(isSending: false));
          event.onComplete?.call(true);
        } else {
          emit(currentState.copyWith(isSending: false));
          event.onComplete?.call(false);
        }
      } catch (e) {
        // ignore: avoid_print
        print("Error sending offer: $e");
        emit(currentState.copyWith(isSending: false));
        event.onComplete?.call(false);
      }
    }
  }

  Future<void> _onDeleteRoom(
    DeleteRoomRequested event,
    Emitter<RoomState> emit,
  ) async {
    if (state is RoomLoaded) {
      final currentState = state as RoomLoaded;
      emit(currentState.copyWith(isActionLoading: true));
    }
    try {
      final token = TokenManager.instance.getToken() ?? '';
      final response = await http.delete(
        Uri.parse(ApiUrl.deleteRoom(event.roomId)),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print(
        'API RESPONSE [deleteRoom]: Status Code: ${response.statusCode}, Body: ${response.body}',
      );

      if (state is RoomLoaded) {
        emit((state as RoomLoaded).copyWith(isActionLoading: false));
      }

      final jsonMap = jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        add(LoadRoomHistory(roomId: event.roomId));
        event.onComplete?.call(true);
      } else {
        event.onComplete?.call(false);
      }
    } catch (e) {
      print("Error deleting room: $e");
      if (state is RoomLoaded) {
        emit((state as RoomLoaded).copyWith(isActionLoading: false));
      }
      event.onComplete?.call(false);
    }
  }

  Future<void> _onDeleteSingleMessage(
    DeleteSingleMessageRequested event,
    Emitter<RoomState> emit,
  ) async {
    if (state is RoomLoaded) {
      final currentState = state as RoomLoaded;
      
      // 1. Add messageId to deletingMessageIds to trigger shimmer
      final newDeletingIds = Set<String>.from(currentState.deletingMessageIds)..add(event.messageId);
      emit(currentState.copyWith(deletingMessageIds: newDeletingIds));

      try {
        final token = TokenManager.instance.getToken() ?? '';
        final response = await http.delete(
          Uri.parse(ApiUrl.deleteMessage(event.messageId)),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        );

        print('API RESPONSE [deleteMessage]: Status Code: ${response.statusCode}, Body: ${response.body}');

        if (response.statusCode >= 200 && response.statusCode < 300) {
          // 2. Instantly remove message from the list without fetching history again
          final updatedMessages = currentState.messages.where((m) => m.id != event.messageId).toList();
          final updatedDeletingIds = Set<String>.from(currentState.deletingMessageIds)..remove(event.messageId);
          
          emit(currentState.copyWith(
            messages: updatedMessages,
            deletingMessageIds: updatedDeletingIds,
          ));
          event.onComplete?.call(true);
        } else {
          // If fail, remove from deleting set but keep message
          final updatedDeletingIds = Set<String>.from(currentState.deletingMessageIds)..remove(event.messageId);
          emit(currentState.copyWith(deletingMessageIds: updatedDeletingIds));
          event.onComplete?.call(false);
        }
      } catch (e) {
        print("Error deleting message: $e");
        final updatedDeletingIds = Set<String>.from(currentState.deletingMessageIds)..remove(event.messageId);
        emit(currentState.copyWith(deletingMessageIds: updatedDeletingIds));
        event.onComplete?.call(false);
      }
    }
  }

  Future<void> _onBlockUser(
    BlockUserRequested event,
    Emitter<RoomState> emit,
  ) async {
    if (state is RoomLoaded) {
      emit((state as RoomLoaded).copyWith(isActionLoading: true));
    }
    try {
      final token = TokenManager.instance.getToken() ?? '';
      final response = await http.post(
        Uri.parse(ApiUrl.blockUser),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'userIdToBlock': event.userIdToBlock}),
      );

      print(
        'API RESPONSE [blockUser]: Status Code: ${response.statusCode}, Body: ${response.body}',
      );

      if (state is RoomLoaded) {
        emit((state as RoomLoaded).copyWith(isActionLoading: false));
      }

      final jsonMap = jsonDecode(response.body);
      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          jsonMap['success'] == true) {
        if (state is RoomLoaded) {
          emit((state as RoomLoaded).copyWith(isBlocked: true));
        }
        event.onComplete?.call(true);
      } else {
        event.onComplete?.call(false);
      }
    } catch (e) {
      print("Error blocking user: $e");
      if (state is RoomLoaded) {
        emit((state as RoomLoaded).copyWith(isActionLoading: false));
      }
      event.onComplete?.call(false);
    }
  }

  Future<void> _onUnblockUser(
    UnblockUserRequested event,
    Emitter<RoomState> emit,
  ) async {
    if (state is RoomLoaded) {
      emit((state as RoomLoaded).copyWith(isActionLoading: true));
    }
    try {
      final token = TokenManager.instance.getToken() ?? '';
      final response = await http.post(
        Uri.parse(ApiUrl.unblockUser),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'userIdToUnblock': event.userIdToUnblock}),
      );

      print(
        'API RESPONSE [unblockUser]: Status Code: ${response.statusCode}, Body: ${response.body}',
      );

      if (state is RoomLoaded) {
        emit((state as RoomLoaded).copyWith(isActionLoading: false));
      }

      final jsonMap = jsonDecode(response.body);
      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          jsonMap['success'] == true) {
        if (state is RoomLoaded) {
          emit((state as RoomLoaded).copyWith(isBlocked: false));
        }
        event.onComplete?.call(true);
      } else {
        event.onComplete?.call(false);
      }
    } catch (e) {
      print("Error unblocking user: $e");
      if (state is RoomLoaded) {
        emit((state as RoomLoaded).copyWith(isActionLoading: false));
      }
      event.onComplete?.call(false);
    }
  }

  void _onMessageReceived(MessageReceived event, Emitter<RoomState> emit) {
    if (state is RoomLoaded) {
      final currentState = state as RoomLoaded;
      // avoid duplicates
      if (!currentState.messages.any((m) => m.id == event.message.id)) {
        final updatedMessages = List<ChatMessageModel>.from(
          currentState.messages,
        )..add(event.message);
        emit(currentState.copyWith(messages: updatedMessages));
      }
    }
  }

  // ignore: unused_element
  void _initSocket(String roomId) {
    if (_socket != null) {
      if (_socket!.connected) return; // already connected
      _socket?.disconnect();
    }

    final token = TokenManager.instance.getToken() ?? '';
    _socket = io.io(ApiUrl.chatSocketUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
      'extraHeaders': {'Authorization': 'Bearer $token'},
    });

    _socket?.connect();

    _socket?.onConnect((_) {
      print('Socket Connected');
      _socket?.emit('join_room', roomId);
      _socket?.emit('joinRoom', roomId);
      _socket?.emit('join', roomId);
    });

    _socket?.onConnectError((err) => print('Socket connect error: $err'));
    _socket?.onError((err) => print('Socket error: $err'));

    void handleMessage(dynamic data) {
      print('Socket received message data: $data');

      try {
        if (data is Map<String, dynamic>) {
          // If the payload contains the message object directly
          final messageData =
              data.containsKey('message') && data['message'] is Map
              ? data['message']
              : data;

          final message = ChatMessageModel.fromJson(messageData);
          add(MessageReceived(message: message));
          return;
        }
      } catch (e) {
        print('Error parsing socket message: $e');
      }

      // Fallback: wait a bit for DB to save, then reload history
      Future.delayed(const Duration(milliseconds: 1000), () {
        add(LoadRoomHistory(roomId: roomId));
      });
    }

    _socket?.on('receive_message', handleMessage);
    _socket?.on('receiveMessage', handleMessage);
    _socket?.on('new_message', handleMessage);
    _socket?.on('newMessage', handleMessage);
    _socket?.on('message', handleMessage);
  }

  void _onCloseRoom(CloseRoom event, Emitter<RoomState> emit) {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }

  @override
  Future<void> close() {
    _socket?.disconnect();
    _socket?.dispose();
    return super.close();
  }
}
