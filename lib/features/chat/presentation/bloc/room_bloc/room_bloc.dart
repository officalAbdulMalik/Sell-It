// import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:cell_it/core/constants/api_url.dart';
// import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/chat/data/models/chat_message_model.dart';
import 'room_event.dart';
import 'room_state.dart';

class RoomBloc extends Bloc<RoomEvent, RoomState> {
  io.Socket? _socket;

  RoomBloc() : super(RoomInitial()) {
    on<InitRoomRequested>(_onInitRoom);
    on<LoadRoomHistory>(_onLoadRoomHistory);
    on<SendMessageRequested>(_onSendMessage);
    on<MessageReceived>(_onMessageReceived);
    on<CloseRoom>(_onCloseRoom);
  }

  Future<void> _onInitRoom(
    InitRoomRequested event,
    Emitter<RoomState> emit,
  ) async {
    emit(RoomLoading());
    try {
      // API call commented out for local UI testing
      /*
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

      if (response.statusCode == 200 && jsonMap['success'] == true) {
        final data = jsonMap['data'] as Map<String, dynamic>;
        final roomId = data['_id'];
        
        // Next step is to load the history for this room
        add(LoadRoomHistory(roomId: roomId));
      } else {
        final errorMsg = jsonMap['message'] ?? 'Failed to initialize room';
        emit(RoomFailure(message: errorMsg));
      }
      */

      // Mock Response for Local Testing
      await Future.delayed(const Duration(milliseconds: 500));
      add(LoadRoomHistory(roomId: event.adId.isNotEmpty ? event.adId : 'room-1'));
    } catch (e) {
      emit(RoomFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadRoomHistory(
    LoadRoomHistory event,
    Emitter<RoomState> emit,
  ) async {
    try {
      // API call commented out for local UI testing
      /*
      final token = TokenManager.instance.getToken() ?? '';
      
      final response = await http.get(
        Uri.parse(ApiUrl.getRoomMessages(event.roomId)),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      final jsonMap = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonMap['success'] == true) {
        final dataList = jsonMap['data'] as List<dynamic>? ?? [];
        final messages = dataList.map((e) => ChatMessageModel.fromJson(e)).toList();
        
        // Reverse to show newest at bottom if list comes oldest first
        // If API returns newest first, depends on UI setup. Usually list views in chat are reversed.
        // We'll pass it exactly as is for now.
        
        // Initialize socket
        _initSocket(event.roomId);
        
        emit(RoomLoaded(
          messages: messages,
          roomId: event.roomId,
          adId: '', // Ad ID could be passed down, but not strictly needed for UI here
        ));
      } else {
        final errorMsg = jsonMap['message'] ?? 'Failed to load messages';
        emit(RoomFailure(message: errorMsg));
      }
      */

      // Mock Response for Local Testing
      await Future.delayed(const Duration(milliseconds: 800));
      final List<ChatMessageModel> messages = [
        ChatMessageModel(
          id: 'msg-1',
          roomId: event.roomId,
          senderId: 'other',
          message: 'Hello! Are you interested in this MacBook / Device?',
          isRead: true,
          createdAt: DateTime.now().subtract(const Duration(minutes: 10)).toIso8601String(),
          updatedAt: DateTime.now().subtract(const Duration(minutes: 10)).toIso8601String(),
        ),
        ChatMessageModel(
          id: 'msg-2',
          roomId: event.roomId,
          senderId: 'me',
          message: 'Hi, yes! Is it still available?',
          isRead: true,
          createdAt: DateTime.now().subtract(const Duration(minutes: 8)).toIso8601String(),
          updatedAt: DateTime.now().subtract(const Duration(minutes: 8)).toIso8601String(),
        ),
        ChatMessageModel(
          id: 'msg-3',
          roomId: event.roomId,
          senderId: 'other',
          message: 'Yes, it is! I can ship it today.',
          isRead: true,
          createdAt: DateTime.now().subtract(const Duration(minutes: 5)).toIso8601String(),
          updatedAt: DateTime.now().subtract(const Duration(minutes: 5)).toIso8601String(),
        ),
        ChatMessageModel(
          id: 'msg-audio',
          roomId: event.roomId,
          senderId: 'other',
          message: '[Audio:0:12]',
          isRead: true,
          createdAt: DateTime.now().subtract(const Duration(minutes: 3)).toIso8601String(),
          updatedAt: DateTime.now().subtract(const Duration(minutes: 3)).toIso8601String(),
        ),
      ];
      emit(RoomLoaded(
        messages: messages,
        roomId: event.roomId,
        adId: '',
      ));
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
        // API call commented out for local UI testing
        /*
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
          }),
        );

        final jsonMap = jsonDecode(response.body);
        if (response.statusCode == 200 && jsonMap['success'] == true) {
          final newMessage = ChatMessageModel.fromJson(jsonMap['data']);
          
          final updatedMessages = List<ChatMessageModel>.from(currentState.messages)..add(newMessage);
          emit(currentState.copyWith(messages: updatedMessages));
          
          // Optionally emit via socket if server doesn't auto-broadcast to sender
        }
        */

        // Mock Response for Local Testing
        final myMsg = ChatMessageModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          roomId: currentState.roomId,
          senderId: 'me',
          message: event.message,
          isRead: true,
          createdAt: DateTime.now().toIso8601String(),
          updatedAt: DateTime.now().toIso8601String(),
        );
        final updatedMessages = List<ChatMessageModel>.from(currentState.messages)..add(myMsg);
        emit(currentState.copyWith(messages: updatedMessages));

        // Simulate a reply after 1 second
        Future.delayed(const Duration(seconds: 1), () {
          if (!isClosed) {
            final replyMsg = ChatMessageModel(
              id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
              roomId: currentState.roomId,
              senderId: 'other',
              message: 'Thanks for the message! I will get back to you shortly.',
              isRead: false,
              createdAt: DateTime.now().toIso8601String(),
              updatedAt: DateTime.now().toIso8601String(),
            );
            add(MessageReceived(message: replyMsg));
          }
        });
      } catch (e) {
        // ignore: avoid_print
        print("Error sending message: $e");
      }
    }
  }

  void _onMessageReceived(
    MessageReceived event,
    Emitter<RoomState> emit,
  ) {
    if (state is RoomLoaded) {
      final currentState = state as RoomLoaded;
      // avoid duplicates
      if (!currentState.messages.any((m) => m.id == event.message.id)) {
        final updatedMessages = List<ChatMessageModel>.from(currentState.messages)..add(event.message);
        emit(currentState.copyWith(messages: updatedMessages));
      }
    }
  }

  // ignore: unused_element
  void _initSocket(String roomId) {
    if (_socket != null) {
      _socket?.disconnect();
    }
    
    _socket = io.io(ApiUrl.chatSocketUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });
    
    _socket?.connect();
    
    _socket?.onConnect((_) {
      print('Socket Connected');
      _socket?.emit('join_room', roomId);
    });

    _socket?.on('receive_message', (data) {
      print('Socket received message: $data');
      if (data != null) {
        try {
          final message = ChatMessageModel.fromJson(data);
          add(MessageReceived(message: message));
        } catch(e) {
          print('Error parsing socket message $e');
        }
      }
    });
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
