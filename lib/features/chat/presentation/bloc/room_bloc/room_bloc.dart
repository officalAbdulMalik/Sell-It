import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:cell_it/core/constants/api_url.dart';

import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/core/utils/socket_payload.dart';
import 'package:cell_it/features/chat/data/models/chat_message_model.dart';
import 'room_event.dart';
import 'room_state.dart';

class RoomBloc extends Bloc<RoomEvent, RoomState> {
  io.Socket? _socket;
  String? _currentRoomId;

  RoomBloc() : super(RoomInitial()) {
    on<InitRoomRequested>(_onInitRoom);
    on<LoadRoomHistory>(_onLoadRoomHistory);
    on<SendMessageRequested>(_onSendMessage);
    on<SendMediaMessageRequested>(_onSendMediaMessage);
    on<SendLocationRequested>(_onSendLocation);
    on<SendOfferRequested>(_onSendOffer);
    on<DeleteRoomRequested>(_onDeleteRoom);
    on<DeleteSingleMessageRequested>(_onDeleteSingleMessage);
    on<BlockUserRequested>(_onBlockUser);
    on<UnblockUserRequested>(_onUnblockUser);
    on<MessageReceived>(_onMessageReceived);
    on<OnlineUsersListReceived>(_onOnlineUsersListReceived);
    on<UserStatusChanged>(_onUserStatusChanged);
    on<CloseRoom>(_onCloseRoom);
    on<MessageBlockedEvent>(_onMessageBlocked);
    on<UserBlockedEvent>(_onUserBlocked);
    on<UserUnblockedEvent>(_onUserUnblocked);
    on<ClearToastMessage>(_onClearToastMessage);
  }

  void _onMessageBlocked(MessageBlockedEvent event, Emitter<RoomState> emit) {
    if (state is RoomLoaded) {
      final currentState = state as RoomLoaded;
      emit(currentState.copyWith(toastMessage: event.reason));
    }
  }

  void _onUserBlocked(UserBlockedEvent event, Emitter<RoomState> emit) {
    if (state is RoomLoaded) {
      final currentState = state as RoomLoaded;
      emit(currentState.copyWith(isBlockedByOtherUser: true));
    }
  }

  void _onUserUnblocked(UserUnblockedEvent event, Emitter<RoomState> emit) {
    if (state is RoomLoaded) {
      final currentState = state as RoomLoaded;
      emit(currentState.copyWith(isBlockedByOtherUser: false));
    }
  }

  void _onClearToastMessage(ClearToastMessage event, Emitter<RoomState> emit) {
    if (state is RoomLoaded) {
      final currentState = state as RoomLoaded;
      emit(currentState.copyWith(clearToast: true));
    }
  }

  Future<void> _onSendMediaMessage(
    SendMediaMessageRequested event,
    Emitter<RoomState> emit,
  ) async {
    if (state is RoomLoaded) {
      final currentState = state as RoomLoaded;
      String tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
      try {
        final token = TokenManager.instance.getToken() ?? '';

        String currentUserId = '';
        final userStr = SharedPref.instance.getUser();
        if (userStr != null && userStr.isNotEmpty) {
          try {
            final map = jsonDecode(userStr);
            currentUserId = map['_id'] ?? map['id'] ?? '';
          } catch (_) {}
        }

        // Optimistically insert the message so it renders instantly
        final tempMessage = ChatMessageModel(
          id: tempId,
          roomId: currentState.roomId,
          senderId: currentUserId,
          message: '',
          messageType: event.messageType,
          mediaUrl: 'local:${event.filePath}',
          isRead: true,
          createdAt: DateTime.now().toIso8601String(),
          updatedAt: DateTime.now().toIso8601String(),
        );
        final newMessages = List<ChatMessageModel>.from(currentState.messages)
          ..add(tempMessage);
        emit(currentState.copyWith(messages: newMessages));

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
          mimeType = 'audio/mpeg';
          uploadFilename = 'voice_note.mp3';
        } else if (event.messageType == 'image') {
          final ext = event.filePath.split('.').last.toLowerCase();
          if (ext == 'png')
            mimeType = 'image/png';
          else if (ext == 'gif')
            mimeType = 'image/gif';
          else if (ext == 'webp')
            mimeType = 'image/webp';
          else
            mimeType = 'image/jpeg';
        }

        request.files.add(
          await http.MultipartFile.fromPath(
            'media',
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
            if (jsonMap['data'] != null) {
              try {
                final data = jsonMap['data'];
                final messageData =
                    data is Map<String, dynamic> &&
                        data.containsKey('message')
                    ? data['message']
                    : data;
                final message = ChatMessageModel.fromJson(messageData);

                if (state is RoomLoaded) {
                  final st = state as RoomLoaded;
                  final updatedMsgs = List<ChatMessageModel>.from(st.messages);

                  final socketAlreadyAdded = updatedMsgs.any(
                    (m) => m.id == message.id,
                  );
                  final idx = updatedMsgs.indexWhere((m) => m.id == tempId);

                  if (socketAlreadyAdded) {
                    if (idx != -1) {
                      updatedMsgs.removeAt(idx);
                      emit(st.copyWith(messages: updatedMsgs));
                    }
                  } else {
                    if (idx != -1) {
                      updatedMsgs[idx] = message;
                      emit(st.copyWith(messages: updatedMsgs));
                    } else {
                      add(MessageReceived(message: message));
                    }
                  }
                }
              } catch (e) {
                add(LoadRoomHistory(roomId: currentState.roomId));
              }
            } else {
              add(LoadRoomHistory(roomId: currentState.roomId));
            }
          } else {
            _setErrorForMessage(tempId, state is RoomLoaded ? (state as RoomLoaded) : currentState, emit);
          }
        } else {
          _setErrorForMessage(tempId, state is RoomLoaded ? (state as RoomLoaded) : currentState, emit);
        }
      } catch (e) {
        print("Error sending media message: $e");
        _setErrorForMessage(tempId, state is RoomLoaded ? (state as RoomLoaded) : currentState, emit);
      }
    }
  }

  void _setErrorForMessage(
    String messageId,
    RoomLoaded currentState,
    Emitter<RoomState> emit,
  ) {
    final idx = currentState.messages.indexWhere((m) => m.id == messageId);
    if (idx != -1) {
      final msgs = List<ChatMessageModel>.from(currentState.messages);
      msgs[idx] = msgs[idx].copyWith(hasError: true);
      emit(currentState.copyWith(messages: msgs));
    }
  }

  Future<void> _onSendLocation(
    SendLocationRequested event,
    Emitter<RoomState> emit,
  ) async {
    if (state is RoomLoaded) {
      final currentState = state as RoomLoaded;

      String tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
      String currentUserId = '';
      final userStr = SharedPref.instance.getUser();
      if (userStr != null && userStr.isNotEmpty) {
        try {
          final map = jsonDecode(userStr);
          currentUserId = map['_id'] ?? map['id'] ?? '';
        } catch (_) {}
      }

      final tempMessage = ChatMessageModel(
        id: tempId,
        roomId: currentState.roomId,
        senderId: currentUserId,
        message: '',
        messageType: 'location',
        mediaUrl: '',
        isRead: true,
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
        latitude: event.latitude,
        longitude: event.longitude,
      );

      final newMessages = List<ChatMessageModel>.from(currentState.messages)
        ..add(tempMessage);
      emit(currentState.copyWith(messages: newMessages));

      try {
        final token = TokenManager.instance.getToken() ?? '';

        final request = http.MultipartRequest(
          'POST',
          Uri.parse(ApiUrl.sendRoomMediaMessage), // As per Postman screenshot
        );
        request.headers['Authorization'] = 'Bearer $token';
        request.fields['roomId'] = currentState.roomId;
        request.fields['messageType'] = 'location';
        request.fields['latitude'] = event.latitude.toString();
        request.fields['longitude'] = event.longitude.toString();

        final streamedResponse = await request.send();
        final response = await http.Response.fromStream(streamedResponse);

        print('API RESPONSE [sendLocationMessage]: ${response.body}');
        emit(currentState.copyWith(isSending: false));

        if (response.statusCode >= 200 && response.statusCode < 300) {
          final jsonMap = jsonDecode(response.body);
          if (jsonMap['success'] == true && jsonMap['data'] != null) {
            try {
              final data = jsonMap['data'];
              final messageData =
                  data is Map<String, dynamic> && data.containsKey('message')
                  ? data['message']
                  : data;
              final message = ChatMessageModel.fromJson(messageData);
              if (state is RoomLoaded) {
                final st = state as RoomLoaded;
                final updatedMsgs = List<ChatMessageModel>.from(st.messages);

                final socketAlreadyAdded = updatedMsgs.any(
                  (m) => m.id == message.id,
                );
                final idx = updatedMsgs.indexWhere((m) => m.id == tempId);

                if (socketAlreadyAdded) {
                  if (idx != -1) {
                    updatedMsgs.removeAt(idx);
                    emit(st.copyWith(messages: updatedMsgs));
                  }
                } else {
                  if (idx != -1) {
                    updatedMsgs[idx] = message;
                    emit(st.copyWith(messages: updatedMsgs));
                  } else {
                    add(MessageReceived(message: message));
                  }
                }
              }
            } catch (e) {
              add(LoadRoomHistory(roomId: currentState.roomId));
            }
          } else {
            add(LoadRoomHistory(roomId: currentState.roomId));
          }
        }
      } catch (e) {
        print("Error sending location message: $e");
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
        add(
          LoadRoomHistory(
            roomId: event.roomId!,
            otherUserId: event.otherUserId,
          ),
        );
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
        add(LoadRoomHistory(roomId: roomId, otherUserId: event.otherUserId));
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

        String currentUserId = '';
        final userStr = SharedPref.instance.getUser();
        if (userStr != null && userStr.isNotEmpty) {
          try {
            final map = jsonDecode(userStr);
            currentUserId = map['_id'] ?? map['id'] ?? '';
          } catch (_) {}
        }

        String? otherId = event.otherUserId;
        if (otherId == null) {
          for (var msg in messages) {
            if (msg.senderId != currentUserId) {
              otherId = msg.senderId;
              break;
            }
          }
        }

        final isBlockedLocal = otherId != null
            ? SharedPref.instance.isUserBlockedLocal(otherId)
            : false;

        bool previousIsOnline = false;
        String? previousLastSeen;

        if (state is RoomLoaded) {
          previousIsOnline = (state as RoomLoaded).isOnline;
          previousLastSeen = (state as RoomLoaded).lastSeen;
        }

        emit(
          RoomLoaded(
            messages: messages,
            roomId: event.roomId,
            adId:
                '', // Ad ID could be passed down, but not strictly needed for UI here
            otherUserId: otherId,
            isBlocked: isBlockedLocal,
            isOnline: previousIsOnline,
            lastSeen: previousLastSeen,
          ),
        );

        // Initialize socket AFTER state is RoomLoaded, so socket events aren't ignored
        _initSocket(event.roomId);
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

      String tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
      String currentUserId = '';
      final userStr = SharedPref.instance.getUser();
      if (userStr != null && userStr.isNotEmpty) {
        try {
          final map = jsonDecode(userStr);
          currentUserId = map['_id'] ?? map['id'] ?? '';
        } catch (_) {}
      }

      final tempMessage = ChatMessageModel(
        id: tempId,
        roomId: currentState.roomId,
        senderId: currentUserId,
        message: event.message,
        messageType: 'text',
        isRead: true,
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      );

      final newMessages = List<ChatMessageModel>.from(currentState.messages)
        ..add(tempMessage);
      emit(currentState.copyWith(messages: newMessages));

      try {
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
          if (jsonMap['data'] != null) {
            try {
              final data = jsonMap['data'];
              final messageData =
                  data is Map<String, dynamic> && data.containsKey('message')
                  ? data['message']
                  : data;
              final realMessage = ChatMessageModel.fromJson(messageData);

              if (state is RoomLoaded) {
                final st = state as RoomLoaded;
                final updatedMsgs = List<ChatMessageModel>.from(st.messages);

                final socketAlreadyAdded = updatedMsgs.any(
                  (m) => m.id == realMessage.id,
                );
                final idx = updatedMsgs.indexWhere((m) => m.id == tempId);

                if (socketAlreadyAdded) {
                  if (idx != -1) {
                    updatedMsgs.removeAt(idx);
                    emit(st.copyWith(messages: updatedMsgs));
                  }
                } else {
                  if (idx != -1) {
                    updatedMsgs[idx] = realMessage;
                    emit(st.copyWith(messages: updatedMsgs));
                  } else {
                    add(MessageReceived(message: realMessage));
                  }
                }
              }
            } catch (e) {
              add(LoadRoomHistory(roomId: currentState.roomId));
            }
          } else {
            add(LoadRoomHistory(roomId: currentState.roomId));
          }
        } else {
          _setErrorForMessage(tempId, state as RoomLoaded, emit);
        }
      } catch (e) {
        // ignore: avoid_print
        print("Error sending message: $e");
        _setErrorForMessage(tempId, state as RoomLoaded, emit);
      }
    }
  }

  Future<void> _onSendOffer(
    SendOfferRequested event,
    Emitter<RoomState> emit,
  ) async {
    if (state is RoomLoaded) {
      final currentState = state as RoomLoaded;
      String tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
      try {
        String currentUserId = '';
        final userStr = SharedPref.instance.getUser();
        if (userStr != null && userStr.isNotEmpty) {
          try {
            final map = jsonDecode(userStr);
            currentUserId = map['_id'] ?? map['id'] ?? '';
          } catch (_) {}
        }

        // Optimistically insert the offer message so it renders instantly in the chat thread
        final tempMessage = ChatMessageModel(
          id: tempId,
          roomId: currentState.roomId,
          senderId: currentUserId,
          message:
              '[Offer:${event.amount}:${event.originalPrice}:${event.percentage}]',
          messageType: 'text',
          isRead: true,
          createdAt: DateTime.now().toIso8601String(),
          updatedAt: DateTime.now().toIso8601String(),
        );

        final newMessages = List<ChatMessageModel>.from(currentState.messages)
          ..add(tempMessage);
        emit(currentState.copyWith(messages: newMessages, isSending: true));

        final token = TokenManager.instance.getToken() ?? '';

        final response = await http.post(
          Uri.parse(ApiUrl.makeOffer),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'roomId': currentState.roomId,
            'offerPrice': num.tryParse(event.amount) ?? event.amount,
          }),
        ).timeout(_offerTimeout);

        print('havemessage offer api ------------ ${response.body}');
        if (response.statusCode >= 200 && response.statusCode < 300) {
          // The offer is placed and its optimistic bubble is already in the
          // chat, so close the sheet now instead of after the second request.
          event.onComplete?.call(true);

          // Send manual offer message to render the white container
          final msgResponse = await http.post(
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
          ).timeout(_offerTimeout);

          print(
            'API RESPONSE [sendOfferMessage]: ${msgResponse.statusCode} - ${msgResponse.body}',
          );

          if (msgResponse.statusCode >= 200 && msgResponse.statusCode < 300) {
            final msgJson = jsonDecode(msgResponse.body);
            if (msgJson['success'] == true && msgJson['data'] != null) {
              try {
                final data = msgJson['data'];
                final messageData =
                    data is Map<String, dynamic> && data.containsKey('message')
                    ? data['message']
                    : data;
                final realMessage = ChatMessageModel.fromJson(messageData);
                if (state is RoomLoaded) {
                  final st = state as RoomLoaded;
                  final updatedMsgs = List<ChatMessageModel>.from(st.messages);
                  final socketAlreadyAdded = updatedMsgs.any(
                    (m) => m.id == realMessage.id,
                  );
                  final idx = updatedMsgs.indexWhere((m) => m.id == tempId);
                  if (socketAlreadyAdded) {
                    if (idx != -1) {
                      updatedMsgs.removeAt(idx);
                      emit(st.copyWith(messages: updatedMsgs, isSending: false));
                    }
                  } else {
                    if (idx != -1) {
                      updatedMsgs[idx] = realMessage;
                      emit(st.copyWith(messages: updatedMsgs, isSending: false));
                    } else {
                      add(MessageReceived(message: realMessage));
                    }
                  }
                }
              } catch (e) {
                add(LoadRoomHistory(roomId: currentState.roomId));
              }
            } else {
              add(LoadRoomHistory(roomId: currentState.roomId));
            }
          } else {
            add(LoadRoomHistory(roomId: currentState.roomId));
          }

          if (state is RoomLoaded) {
            emit((state as RoomLoaded).copyWith(isSending: false));
          }
        } else {
          _setErrorForMessage(tempId, state is RoomLoaded ? (state as RoomLoaded) : currentState, emit);
          if (state is RoomLoaded) {
            emit((state as RoomLoaded).copyWith(isSending: false));
          }
          event.onComplete?.call(false);
        }
      } catch (e) {
        // ignore: avoid_print
        print("Error sending offer: $e");
        _setErrorForMessage(tempId, state is RoomLoaded ? (state as RoomLoaded) : currentState, emit);
        if (state is RoomLoaded) {
          emit((state as RoomLoaded).copyWith(isSending: false));
        }
        event.onComplete?.call(false);
      }
    } else {
      // Chat not loaded yet: report back so the sheet's loader stops.
      event.onComplete?.call(false);
    }
  }

  static const _offerTimeout = Duration(seconds: 15);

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
        Uri.parse(ApiUrl.deleteAllMessages(event.roomId)),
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
      final newDeletingIds = Set<String>.from(currentState.deletingMessageIds)
        ..add(event.messageId);
      emit(currentState.copyWith(deletingMessageIds: newDeletingIds));

      try {
        final token = TokenManager.instance.getToken() ?? '';
        final response = await http.delete(
          Uri.parse(ApiUrl.deleteSingleMessage(event.messageId)),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        );

        print(
          'API RESPONSE [deleteMessage]: Status Code: ${response.statusCode}, Body: ${response.body}',
        );

        if (response.statusCode >= 200 && response.statusCode < 300) {
          // 2. Instantly remove message from the list without fetching history again
          final updatedMessages = currentState.messages
              .where((m) => m.id != event.messageId)
              .toList();
          final updatedDeletingIds = Set<String>.from(
            currentState.deletingMessageIds,
          )..remove(event.messageId);

          emit(
            currentState.copyWith(
              messages: updatedMessages,
              deletingMessageIds: updatedDeletingIds,
            ),
          );
          event.onComplete?.call(true);
        } else {
          // If fail, remove from deleting set but keep message
          final updatedDeletingIds = Set<String>.from(
            currentState.deletingMessageIds,
          )..remove(event.messageId);
          emit(currentState.copyWith(deletingMessageIds: updatedDeletingIds));
          event.onComplete?.call(false);
        }
      } catch (e) {
        print("Error deleting message: $e");
        final updatedDeletingIds = Set<String>.from(
          currentState.deletingMessageIds,
        )..remove(event.messageId);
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
        await SharedPref.instance.blockUserLocal(event.userIdToBlock);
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
        await SharedPref.instance.unblockUserLocal(event.userIdToUnblock);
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
        );

        String currentUserId = '';
        final userStr = SharedPref.instance.getUser();
        if (userStr != null && userStr.isNotEmpty) {
          try {
            final map = jsonDecode(userStr);
            currentUserId = map['_id'] ?? map['id'] ?? '';
          } catch (_) {}
        }

        bool replacedTemp = false;
        if (event.message.senderId == currentUserId) {
          final tempIdx = updatedMessages.indexWhere((m) {
            if (!m.id.startsWith('temp_')) return false;
            if (m.messageType != event.message.messageType) return false;
            // For text messages, check exact text content
            if (event.message.messageType == 'text') {
              return m.message == event.message.message;
            }
            // For media messages (audio, image, etc.), matching the most recent temp of that messageType is sufficient
            return true;
          });
          if (tempIdx != -1) {
            updatedMessages[tempIdx] = event.message;
            replacedTemp = true;
          }
        }

        if (!replacedTemp) {
          updatedMessages.add(event.message);
        }

        String? newOtherId = currentState.otherUserId;
        if (newOtherId == null && event.message.senderId != currentUserId) {
          newOtherId = event.message.senderId;
        }

        emit(
          currentState.copyWith(
            messages: updatedMessages,
            otherUserId: newOtherId,
          ),
        );
      }
    }
  }

  // ignore: unused_element
  void _initSocket(String roomId) {
    if (_socket != null) {
      if (_currentRoomId == roomId && _socket!.connected)
        return; // already connected to THIS room
      _socket?.disconnect();
      _socket?.dispose();
      _socket = null;
    }

    _currentRoomId = roomId;

    final token = TokenManager.instance.getToken() ?? '';

    String userId = '';
    final userStr = SharedPref.instance.getUser();
    if (userStr != null && userStr.isNotEmpty) {
      try {
        final userMap = jsonDecode(userStr);
        userId = userMap['id'] ?? userMap['_id'] ?? '';
      } catch (e) {
        print('Error parsing user data: $e');
      }
    }

    _socket = io.io(ApiUrl.chatSocketUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
      'forceNew': true,
      'query': {'userId': userId},
      'auth': {'userId': userId}, // Required by backend
      'extraHeaders': {'Authorization': 'Bearer $token'},
    });

    _socket?.onConnect((_) {
      print('=== SOCKET CONNECTED ===');
      log("Socket connected-------------->");
      // 1. Join Personal Room (for global inbox counts)
      if (userId.isNotEmpty) {
        print('=== SOCKET EMITTING: join_personal_room -> $userId ===');
        _socket?.emit('join_personal_room', userId);
      }

      // 2. Join Conversation (specific chat)
      print('=== SOCKET EMITTING: join_conversation -> $roomId ===');
      _socket?.emit('join_conversation', {'conversationId': roomId});

      // 3. Legacy join_room (as requested by backend spec)
      print('=== SOCKET EMITTING: join_room -> $roomId ===');
      _socket?.emit('join_room', roomId);

      // 4. Ask for online users (Payload is None per backend spec)
      print('=== SOCKET EMITTING: get_online_users ===');
      _socket?.emit('get_online_users');
    });

    _socket?.on('online_users_list', (data) {
      print(
        '=== SOCKET EVENT [online_users_list] Received raw data: $data ===',
      );
      if (data is List) {
        // Backend may send plain string IDs or objects like {userId: "abc"}
        final onlineUserIds = data.map((e) {
          if (e is Map) {
            final m = Map<String, dynamic>.from(e);
            return (m['userId'] ?? m['_id'] ?? m['id'] ?? e).toString();
          }
          return e.toString();
        }).toList();
        print(
          '=== SOCKET EVENT [online_users_list] Parsed IDs: $onlineUserIds ===',
        );
        add(OnlineUsersListReceived(onlineUserIds: onlineUserIds));
      } else {
        print(
          '=== SOCKET EVENT [online_users_list] Expected List, but got: ${data.runtimeType} ===',
        );
      }
    });

    _socket?.on('user_status_change', (data) {
      print(
        '=== SOCKET EVENT [user_status_change] Received raw data: $data ===',
      );
      // socket_io_client delivers data as Map<dynamic,dynamic>, not Map<String,dynamic>
      // so we must check `is Map` and then cast, not `is Map<String, dynamic>`
      if (data is Map) {
        final map = Map<String, dynamic>.from(data);
        final userId = map['userId']?.toString() ?? '';
        final isOnline = map['isOnline'] == true;
        final lastSeen = map['lastSeen']?.toString();
        print(
          '=== SOCKET EVENT [user_status_change] Parsed -> userId: $userId, isOnline: $isOnline, lastSeen: $lastSeen ===',
        );
        add(
          UserStatusChanged(
            userId: userId,
            isOnline: isOnline,
            lastSeen: lastSeen,
          ),
        );
      } else {
        print(
          '=== SOCKET EVENT [user_status_change] Expected Map, but got: ${data.runtimeType} ===',
        );
      }
    });

    _socket?.onConnectError(
      (err) => print('=== Socket connect error: $err ==='),
    );
    _socket?.onError((err) => print('=== Socket error: $err ==='));
    _socket?.onDisconnect((_) => print('=== Socket Disconnected ==='));

    void handleMessage(dynamic data) {
      print('=== Socket received message data: $data ===');

      try {
        final map = socketPayloadAsMap(data);
        if (map != null) {
          // If the payload contains the message object directly
          final messageData = socketPayloadAsMap(map['message']) ?? map;

          final message = ChatMessageModel.fromJson(messageData);
          add(MessageReceived(message: message));
          return;
        }
      } catch (e) {
        print('=== Error parsing socket message: $e ===');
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

    _socket?.on('message_blocked', (data) {
      print('=== SOCKET EVENT [message_blocked] Received: $data ===');
      final map = socketPayloadAsMap(data);
      if (map != null) {
        final reason = map['reason']?.toString() ?? 'Message blocked';
        add(MessageBlockedEvent(reason: reason));
      }
    });

    _socket?.on('user_blocked', (data) {
      print('=== SOCKET EVENT [user_blocked] Received: $data ===');
      final map = socketPayloadAsMap(data);
      if (map != null) {
        final blockedBy = map['blockedBy']?.toString() ?? '';
        add(UserBlockedEvent(blockedByUserId: blockedBy));
      }
    });

    _socket?.on('user_unblocked', (data) {
      print('=== SOCKET EVENT [user_unblocked] Received: $data ===');
      final map = socketPayloadAsMap(data);
      if (map != null) {
        final unblockedBy = map['unblockedBy']?.toString() ?? '';
        add(UserUnblockedEvent(unblockedByUserId: unblockedBy));
      }
    });

    print('=== CALLING SOCKET CONNECT() NOW ===');
    _socket?.connect();
  }

  void _onCloseRoom(CloseRoom event, Emitter<RoomState> emit) {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _currentRoomId = null;
    emit(RoomInitial());
  }

  void _onOnlineUsersListReceived(
    OnlineUsersListReceived event,
    Emitter<RoomState> emit,
  ) {
    if (state is RoomLoaded) {
      final currentState = state as RoomLoaded;
      if (currentState.otherUserId != null) {
        final isOnline = event.onlineUserIds.contains(currentState.otherUserId);
        emit(currentState.copyWith(isOnline: isOnline));
      } else {
        // If otherUserId is null, try finding from messages
        final token = TokenManager.instance.getToken();
        String currentUserId = '';
        if (token != null && token.isNotEmpty) {
          final userStr = SharedPref.instance.getUser();
          if (userStr != null && userStr.isNotEmpty) {
            try {
              final map = jsonDecode(userStr);
              currentUserId = map['_id'] ?? map['id'] ?? '';
            } catch (_) {}
          }
        }

        String? otherId;
        for (var msg in currentState.messages) {
          if (msg.senderId != currentUserId) {
            otherId = msg.senderId;
            break;
          }
        }
        if (otherId != null) {
          final isOnline = event.onlineUserIds.contains(otherId);
          emit(currentState.copyWith(isOnline: isOnline, otherUserId: otherId));
        }
      }
    }
  }

  void _onUserStatusChanged(UserStatusChanged event, Emitter<RoomState> emit) {
    if (state is RoomLoaded) {
      final currentState = state as RoomLoaded;
      if (currentState.otherUserId != null &&
          currentState.otherUserId == event.userId) {
        emit(
          currentState.copyWith(
            isOnline: event.isOnline,
            lastSeen: event.lastSeen,
          ),
        );
      } else if (currentState.otherUserId == null) {
        // Same fallback check
        String currentUserId = '';
        final userStr = SharedPref.instance.getUser();
        if (userStr != null && userStr.isNotEmpty) {
          try {
            final map = jsonDecode(userStr);
            currentUserId = map['_id'] ?? map['id'] ?? '';
          } catch (_) {}
        }
        String? otherId;
        for (var msg in currentState.messages) {
          if (msg.senderId != currentUserId) {
            otherId = msg.senderId;
            break;
          }
        }
        if (otherId != null && otherId == event.userId) {
          emit(
            currentState.copyWith(
              isOnline: event.isOnline,
              lastSeen: event.lastSeen,
              otherUserId: otherId,
            ),
          );
        }
      }
    }
  }

  @override
  Future<void> close() {
    print('SOCKET EMITTING: set_offline');
    _socket?.emit('set_offline');
    _socket?.disconnect();
    _socket?.dispose();
    return super.close();
  }
}
