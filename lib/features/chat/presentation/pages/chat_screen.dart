import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/navigation/presentation/pages/main_navigation_screen.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_barrel.dart';

class ChatScreen extends StatefulWidget {
  final void Function(int)? onNavigateTab;
  const ChatScreen({super.key, this.onNavigateTab});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  int _selectedTabIndex = 0; // Default to All
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _tabletGlobalSearchController =
      TextEditingController();
  late InboxBloc _inboxBloc;
  String? _selectedAdId;
  String? _selectedSellerName;
  String? _selectedRoomId;
  String? _selectedOtherUserId;
  Set<String> _onlineUserIds = {};
  final Map<String, int> _liveUnreadCounts = {};
  String _myUserId = '';
  io.Socket? _socket;

  @override
  void initState() {
    super.initState();
    _inboxBloc = context.read<InboxBloc>();
    // Only load chat data if the user is authenticated
    if (TokenManager.instance.hasToken()) {
      _initSocket();
      _inboxBloc.add(GetInboxRequested(filter: 'all'));
    }
    _searchController.addListener(() {
      if (!TokenManager.instance.hasToken()) return;
      final filter = _getFilterString();
      _inboxBloc.add(
        GetInboxRequested(filter: filter, searchQuery: _searchController.text),
      );
    });
  }

  String _getFilterString() {
    if (_selectedTabIndex == 1) return 'buying';
    if (_selectedTabIndex == 2) return 'selling';
    return 'all';
  }

  void _initSocket() {
    final userStr = SharedPref.instance.getUser();
    String myUserId = '';
    if (userStr != null && userStr.isNotEmpty) {
      try {
        final userMap = jsonDecode(userStr);
        myUserId = userMap['id'] ?? userMap['_id'] ?? '';
      } catch (_) {}
    }

    if (myUserId.isEmpty) return;
    _myUserId = myUserId;

    final token = TokenManager.instance.getToken() ?? '';

    _socket = io.io(ApiUrl.chatSocketUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
      'forceNew': true,
      'query': {'userId': myUserId},
      'auth': {'userId': myUserId},
      'extraHeaders': {'Authorization': 'Bearer $token'},
    });

    _socket?.onConnect((_) {
      _socket?.emit('join_personal_room', myUserId);
      _socket?.emit('get_online_users');
    });

    _socket?.on('online_users_list', (data) {
      if (data is List) {
        if (mounted) {
          setState(() {
            // Backend may send plain IDs or objects like {userId: "abc"}
            _onlineUserIds = data.map((e) {
              if (e is Map) {
                final m = Map<String, dynamic>.from(e);
                return (m['userId'] ?? m['_id'] ?? m['id'] ?? e).toString();
              }
              return e.toString();
            }).toSet();
          });
        }
      }
    });

    _socket?.on('user_status_change', (data) {
      // socket_io_client delivers data as Map<dynamic,dynamic>, not Map<String,dynamic>
      if (data is Map) {
        final map = Map<String, dynamic>.from(data);
        final userId = map['userId']?.toString();
        final isOnline = map['isOnline'] == true;
        if (userId != null && mounted) {
          setState(() {
            if (isOnline) {
              _onlineUserIds.add(userId);
            } else {
              _onlineUserIds.remove(userId);
            }
          });
        }
      }
    });

    void handleMessage(dynamic data) {
      if (data is Map<String, dynamic>) {
        final messageData =
            data.containsKey('message') && data['message'] is Map
            ? data['message']
            : data;

        final senderId = messageData['senderId']?.toString();
        final roomId =
            messageData['conversationId']?.toString() ??
            messageData['roomId']?.toString();

        if (senderId != null && roomId != null && senderId != _myUserId) {
          if (mounted) {
            setState(() {
              _liveUnreadCounts[roomId] = (_liveUnreadCounts[roomId] ?? 0) + 1;
            });
          }
        }
      }
    }

    _socket?.on('receive_message', (data) {
      handleMessage(data);
      // Reload inbox silently to move the chat to top without showing shimmer
      if (mounted) {
        _inboxBloc.add(
          GetInboxRequested(
            filter: 'all',
            searchQuery: _searchController.text,
            isSilent: true,
          ),
        );
      }
    });
    _socket?.on('receiveMessage', handleMessage);
    _socket?.on('new_message', handleMessage);
    _socket?.on('newMessage', handleMessage);
    _socket?.on('message', handleMessage);

    // Explicit inbox count event from backend
    _socket?.on('inbox_count_updated', (data) {
      if (data is Map<String, dynamic>) {
        final conversationId = data['conversationId']?.toString();
        final incrementBy = data['incrementBy'] is num
            ? (data['incrementBy'] as num).toInt()
            : 1;
        if (conversationId != null && mounted) {
          setState(() {
            _liveUnreadCounts[conversationId] =
                (_liveUnreadCounts[conversationId] ?? 0) + incrementBy;
          });
          _inboxBloc.add(
            GetInboxRequested(
              filter: 'all',
              searchQuery: _searchController.text,
              isSilent: true,
            ),
          );
        }
      }
    });

    _socket?.connect();
  }

  @override
  void dispose() {
    _socket?.disconnect();
    _socket?.dispose();
    _searchController.dispose();
    _tabletGlobalSearchController.dispose();
    super.dispose();
  }

  void _onTabChanged(int index) {
    setState(() => _selectedTabIndex = index);
    _inboxBloc.add(
      GetInboxRequested(filter: 'all', searchQuery: _searchController.text),
    );
  }

  void _navigateToTab(int index) {
    if (widget.onNavigateTab != null) {
      widget.onNavigateTab!(index);
    } else {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => MainNavigationScreen(initialIndex: index),
        ),
        (route) => false,
      );
    }
  }

  void _handleChatSelected(
    String adId,
    String sellerName,
    String? roomId,
    String? otherUserId,
  ) {
    if (roomId != null) {
      setState(() => _liveUnreadCounts[roomId] = 0);
    }
    if (Responsive.isTablet(context)) {
      setState(() {
        _selectedAdId = adId;
        _selectedSellerName = sellerName;
        _selectedRoomId = roomId;
        _selectedOtherUserId = otherUserId;
      });
    } else {
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
          builder: (_) => ConversationScreen(
            adId: adId,
            sellerName: sellerName,
            roomId: roomId,
            otherUserId: otherUserId,
          ),
        ),
      ).then((_) {
        if (mounted) {
          _inboxBloc.add(
            GetInboxRequested(
              filter: _getFilterString(),
              searchQuery: _searchController.text,
              isSilent: true,
            ),
          );
        }
      });
    }
  }

  void _handleAutoSelectFirst(
    String adId,
    String sellerName,
    String? roomId,
    String? otherUserId,
  ) {
    if (mounted && _selectedAdId == null) {
      setState(() {
        _selectedAdId = adId;
        _selectedSellerName = sellerName;
        _selectedRoomId = roomId;
        _selectedOtherUserId = otherUserId;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: null,
        body: Responsive.isTablet(context)
            ? TabletChatView(
                onNavigateTab: _navigateToTab,
                tabletGlobalSearchController: _tabletGlobalSearchController,
                searchController: _searchController,
                selectedTabIndex: _selectedTabIndex,
                onTabChanged: _onTabChanged,
                inboxBloc: _inboxBloc,
                onlineUserIds: _onlineUserIds,
                liveUnreadCounts: _liveUnreadCounts,
                selectedAdId: _selectedAdId,
                selectedSellerName: _selectedSellerName,
                selectedRoomId: _selectedRoomId,
                selectedOtherUserId: _selectedOtherUserId,
                onChatSelected: _handleChatSelected,
                onAutoSelectFirst: _handleAutoSelectFirst,
              )
            : MobileChatView(
                selectedTabIndex: _selectedTabIndex,
                onTabChanged: _onTabChanged,
                searchController: _searchController,
                inboxBloc: _inboxBloc,
                onlineUserIds: _onlineUserIds,
                liveUnreadCounts: _liveUnreadCounts,
                onChatSelected: _handleChatSelected,
              ),
      ),
    );
  }
}
