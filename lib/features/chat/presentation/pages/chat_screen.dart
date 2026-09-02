import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_header.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_item_widget.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_tab_bar.dart';
import 'package:cell_it/features/chat/presentation/widgets/grouped_chat_item_widget.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/chat/presentation/bloc/inbox_bloc/inbox_bloc.dart';
import 'package:cell_it/features/chat/presentation/bloc/inbox_bloc/inbox_event.dart';
import 'package:cell_it/features/chat/presentation/bloc/inbox_bloc/inbox_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'dart:convert';
import 'package:cell_it/features/chat/presentation/pages/conversation_screen.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:cell_it/core/constants/api_url.dart';

import 'package:cell_it/features/search/presentation/pages/search_screen.dart';
import 'package:cell_it/features/home/presentation/widgets/tablet_navigation_bar.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';
import 'package:cell_it/features/home/presentation/widgets/home_top_bar.dart';
import 'package:cell_it/features/navigation/presentation/pages/main_navigation_screen.dart';
import 'package:cell_it/core/utils/responsive.dart';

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
  Map<String, int> _liveUnreadCounts = {};
  String _myUserId = '';
  io.Socket? _socket;

  @override
  void initState() {
    super.initState();
    _inboxBloc = InboxBloc();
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
      } catch (e) {}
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
            _onlineUserIds = data.map((e) => e.toString()).toSet();
          });
        }
      }
    });

    _socket?.on('user_status_change', (data) {
      if (data is Map<String, dynamic>) {
        final userId = data['userId']?.toString();
        final isOnline = data['isOnline'] == true;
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
      print('=== CHAT SCREEN: SOCKET MESSAGE RECEIVED ===');
      print('Raw Data: $data');
      if (data is Map<String, dynamic>) {
        final messageData =
            data.containsKey('message') && data['message'] is Map
            ? data['message']
            : data;

        final senderId = messageData['senderId']?.toString();
        final roomId =
            messageData['conversationId']?.toString() ??
            messageData['roomId']?.toString();

        print(
          'Parsed senderId: $senderId, roomId: $roomId, myUserId: $_myUserId',
        );

        if (senderId != null && roomId != null && senderId != _myUserId) {
          if (mounted) {
            setState(() {
              _liveUnreadCounts[roomId] = (_liveUnreadCounts[roomId] ?? 0) + 1;
            });
            print(
              'Updated unread count for $roomId to ${_liveUnreadCounts[roomId]}',
            );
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
    _inboxBloc.close();
    super.dispose();
  }

  void _onTabChanged(int index) {
    setState(() => _selectedTabIndex = index);
    _inboxBloc.add(
      GetInboxRequested(filter: 'all', searchQuery: _searchController.text),
    );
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
            ? _buildTabletLayout(context)
            : _buildMobileLayout(context),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const ChatHeader(),
          SizedBox(height: 15.sp),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.sp),
            child: ChatTabBar(
              selectedIndex: _selectedTabIndex,
              onTabChanged: _onTabChanged,
            ),
          ),
          SizedBox(height: 8.sp),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.sp),
            child: CustomSearchTextField(
              imagePath: AppImages.searchIcon,
              searchController: _searchController,
              hintText: 'Search Conversations',
            ),
          ),
          SizedBox(height: 10.sp),
          _buildInboxList(),
        ],
      ),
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

  Widget _buildTabletLayout(BuildContext context) {
    return Column(
      children: [
        HomeTopBar(
          onAvatarTap: () => _navigateToTab(4),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.sp, 16.sp, 16.sp, 10.sp),
            child: Column(
              children: [
                CustomSearchTextField(
                  imagePath: AppImages.searchIcon,
                  searchController: _tabletGlobalSearchController,
                  hintText: 'Search for products',
                  readOnly: true,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const SearchScreen(),
                      ),
                    );
                  },
                ),
                SizedBox(height: 15.sp),
                TabletNavigationBar(
                  activeIndex: 1, // Chat is active
                  onHomeTap: () => _navigateToTab(0),
                  onChatTap: () => _navigateToTab(1),
                  onMyAdsTap: () => _navigateToTab(3),
                  onSellTap: () {
                    AuthGate.check(context, () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CreateListingScreen(),
                        ),
                      );
                    });
                  },
                ),
                SizedBox(height: 15.sp),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 11,
                        child: Column(
                          children: [
                            CustomSearchTextField(
                              imagePath: AppImages.searchIcon,
                              searchController: _searchController,
                              hintText: 'Search Conversations',
                            ),
                            SizedBox(height: 8.sp),
                            ChatTabBar(
                              selectedIndex: _selectedTabIndex,
                              onTabChanged: _onTabChanged,
                            ),
                            SizedBox(height: 10.sp),
                            Expanded(
                              child: SingleChildScrollView(
                                child: _buildInboxList(isTablet: true),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 12.sp),
                      Expanded(
                        flex: 14,
                        child: _selectedAdId == null
                            ? _buildPlaceholder()
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(20.r),
                                child: ConversationScreen(
                                  key: ValueKey(
                                    _selectedRoomId ?? _selectedAdId,
                                  ),
                                  adId: _selectedAdId!,
                                  sellerName: _selectedSellerName ?? '',
                                  roomId: _selectedRoomId,
                                  otherUserId: _selectedOtherUserId,
                                  isEmbedded: true,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              AppImages.chatIcon,
              height: 60.sp,
              width: 60.sp,
              color: AppColors.primaryColor,
            ),
            SizedBox(height: 16.sp),
            Text(
              'Select a chat to view\nconversation',
              textAlign: TextAlign.center,
              style: AppTextStyles.title2.copyWith(color: AppColors.dotsColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInboxList({bool isTablet = false}) {
    return BlocProvider.value(
      value: _inboxBloc,
      child: BlocBuilder<InboxBloc, InboxState>(
        builder: (context, state) {
          if (state is InboxLoading) {
            return const _ChatSkeleton();
          } else if (state is InboxInitial || state is InboxFailure) {
            // Show a friendly empty state instead of raw backend error messages
            return SizedBox(
              height: MediaQuery.of(context).size.height * 0.5,
              child: Center(
                child: Text(
                  'No conversations yet.',
                  style: AppTextStyles.bodyMedium17.copyWith(
                    color: AppColors.subtitleTextColor,
                  ),
                ),
              ),
            );
          } else if (state is InboxLoaded) {
            final allInboxes = state.inboxList;

            // Local filtering
            final userStr = SharedPref.instance.getUser();
            String myUserId = '';
            if (userStr != null && userStr.isNotEmpty) {
              try {
                myUserId = jsonDecode(userStr)['_id'] ?? '';
              } catch (e) {}
            }

            final inboxes = allInboxes.where((inbox) {
              if (myUserId.isEmpty) return true;
              final isSelling = inbox.sellerId == myUserId;
              if (_selectedTabIndex == 1) return !isSelling; // Buying
              if (_selectedTabIndex == 2) return isSelling; // Selling
              return true; // All
            }).toList();

            if (isTablet && _selectedAdId == null && inboxes.isNotEmpty) {
              final firstInbox = inboxes.first;
              final isSelling = firstInbox.sellerId == myUserId;
              final otherName = isSelling
                  ? firstInbox.buyerName
                  : firstInbox.sellerName;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && _selectedAdId == null) {
                  setState(() {
                    _selectedAdId = firstInbox.adId;
                    _selectedSellerName = otherName;
                    _selectedRoomId = firstInbox.id;
                    _selectedOtherUserId = isSelling
                        ? firstInbox.buyerId
                        : firstInbox.sellerId;
                  });
                }
              });
            }

            final groupedInboxes = <String, List<dynamic>>{};
            for (var inbox in inboxes) {
              groupedInboxes.putIfAbsent(inbox.adId, () => []).add(inbox);
            }
            final groupKeys = groupedInboxes.keys.toList();

            if (groupKeys.isEmpty) {
              return SizedBox(
                height: MediaQuery.of(context).size.height * 0.5,
                child: Center(
                  child: Text(
                    'No conversations yet.',
                    style: AppTextStyles.bodyMedium17.copyWith(
                      color: AppColors.subtitleTextColor,
                    ),
                  ),
                ),
              );
            }

            // In Buying tab, render each conversation as an individual card (as shown in design)
            if (_selectedTabIndex == 1) {
              return ListView.builder(
                padding: EdgeInsets.fromLTRB(
                  (isTablet || Responsive.isTablet(context)) ? 0 : 16.sp,
                  10.sp,
                  (isTablet || Responsive.isTablet(context)) ? 0 : 16.sp,
                  120.sp,
                ),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: inboxes.length,
                itemBuilder: (context, index) {
                  final inbox = inboxes[index];
                  final isSelling = inbox.sellerId == myUserId;
                  final otherName = isSelling
                      ? inbox.buyerName
                      : inbox.sellerName;
                  final initial = _getUserInitials(otherName);
                  final avatarColor = _getAvatarColor(otherName);
                  final totalUnread = _getParsedUnread(
                    inbox,
                    myUserId,
                    isSelling,
                  );
                  final otherUserId = isSelling
                      ? inbox.buyerId
                      : inbox.sellerId;

                  final chatItemData = ChatItemData(
                    imageUrl: inbox.adImage,
                    title: inbox.suggestedTitle,
                    price: inbox.price,
                    category: inbox.category,
                    userName: otherName.isEmpty ? 'User' : otherName,
                    userInitials: initial,
                    avatarColor: avatarColor,
                    isOnline: _onlineUserIds.contains(otherUserId),
                    time: _formatDate(inbox.lastMessageTime),
                    unreadCount: totalUnread,
                  );

                  return ChatItemWidget(
                    data: chatItemData,
                    adId: inbox.adId,
                    roomId: inbox.id,
                    otherUserId: otherUserId,
                    onChatSelected: (adId, sellerName, roomId, otherUserId) {
                      if (roomId != null) {
                        setState(() => _liveUnreadCounts[roomId] = 0);
                      }
                      if (isTablet || Responsive.isTablet(context)) {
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
                        );
                      }
                    },
                  );
                },
              );
            }

            return ListView.builder(
              padding: EdgeInsets.fromLTRB(
                (isTablet || Responsive.isTablet(context)) ? 0 : 16.sp,
                10.sp,
                (isTablet || Responsive.isTablet(context)) ? 0 : 16.sp,
                120.sp,
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: groupKeys.length,
              itemBuilder: (context, index) {
                final adId = groupKeys[index];
                final adInboxes = groupedInboxes[adId]!;

                if (adInboxes.length == 1) {
                  final inbox = adInboxes.first;
                  final isSelling = inbox.sellerId == myUserId;
                  final otherName = isSelling
                      ? inbox.buyerName
                      : inbox.sellerName;
                  final initial = _getUserInitials(otherName);
                  final avatarColor = _getAvatarColor(otherName);
                  final totalUnread = _getParsedUnread(
                    inbox,
                    myUserId,
                    isSelling,
                  );
                  final otherUserId = isSelling
                      ? inbox.buyerId
                      : inbox.sellerId;

                  final chatItemData = ChatItemData(
                    imageUrl: inbox.adImage,
                    title: inbox.suggestedTitle,
                    price: inbox.price,
                    category: inbox.category,
                    userName: otherName.isEmpty ? 'User' : otherName,
                    userInitials: initial,
                    avatarColor: avatarColor,
                    isOnline: _onlineUserIds.contains(otherUserId),
                    time: _formatDate(inbox.lastMessageTime),
                    unreadCount: totalUnread,
                  );

                  return ChatItemWidget(
                    data: chatItemData,
                    adId: inbox.adId,
                    roomId: inbox.id,
                    otherUserId: otherUserId,
                    onChatSelected: (adId, sellerName, roomId, otherUserId) {
                      if (roomId != null) {
                        setState(() => _liveUnreadCounts[roomId] = 0);
                      }
                      if (isTablet || Responsive.isTablet(context)) {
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
                        );
                      }
                    },
                  );
                } else {
                  final firstInbox = adInboxes.first;
                  final threads = adInboxes.map((inbox) {
                    final isSelling = inbox.sellerId == myUserId;
                    final otherName = isSelling
                        ? inbox.buyerName
                        : inbox.sellerName;
                    final initial = _getUserInitials(otherName);
                    final avatarColor = _getAvatarColor(otherName);
                    final totalUnread = _getParsedUnread(
                      inbox,
                      myUserId,
                      isSelling,
                    );
                    final otherId = isSelling ? inbox.buyerId : inbox.sellerId;

                    return ThreadItemData(
                      adId: inbox.adId,
                      roomId: inbox.id,
                      otherUserId: otherId,
                      userName: otherName.isEmpty ? 'User' : otherName,
                      userInitials: initial,
                      avatarColor: avatarColor,
                      isOnline: _onlineUserIds.contains(otherId),
                      lastMessage: inbox.lastMessage ?? '',
                      time: _formatDate(inbox.lastMessageTime),
                      unreadCount: totalUnread,
                    );
                  }).toList();

                  final groupedData = GroupedChatItemData(
                    imageUrl: firstInbox.adImage,
                    title: firstInbox.suggestedTitle,
                    priceAndCategory:
                        '${firstInbox.price} • ${firstInbox.category}',
                    chatCount: adInboxes.length,
                    threads: threads,
                  );

                  return GroupedChatItemWidget(
                    data: groupedData,
                    onThreadSelected: (adId, sellerName, roomId, otherUserId) {
                      if (roomId != null) {
                        setState(() => _liveUnreadCounts[roomId] = 0);
                      }
                      if (isTablet || Responsive.isTablet(context)) {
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
                        );
                      }
                    },
                  );
                }
              },
            );
          }
          return const SizedBox();
        },
      ),
    );
  }

  int _getParsedUnread(dynamic inbox, String myUserId, bool isSelling) {
    int parsed = 0;
    final dynamic rawUnread = inbox.unreadCount;
    if (rawUnread != null) {
      if (rawUnread is int) {
        parsed = rawUnread;
      } else if (rawUnread is Map) {
        if (rawUnread.containsKey(myUserId)) {
          parsed = int.tryParse(rawUnread[myUserId].toString()) ?? 0;
        } else {
          final roleKey = isSelling ? 'seller' : 'buyer';
          if (rawUnread.containsKey(roleKey)) {
            parsed = int.tryParse(rawUnread[roleKey].toString()) ?? 0;
          }
        }
      } else {
        parsed = int.tryParse(rawUnread.toString()) ?? 0;
      }
    }
    return parsed + (_liveUnreadCounts[inbox.id] ?? 0);
  }

  String _getUserInitials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'U';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return trimmed.substring(0, trimmed.length >= 2 ? 2 : 1).toUpperCase();
  }

  Color _getAvatarColor(String name) {
    const colors = [
      Color(0xFF8B5CF6), // Purple
      Color(0xFF3B82F6), // Blue
      Color(0xFF10B981), // Green
      Color(0xFFF59E0B), // Orange
      Color(0xFFEC4899), // Pink
      Color(0xFF6366F1), // Indigo
      Color(0xFF14B8A6), // Teal
    ];
    if (name.isEmpty) return colors[0];
    final hash = name.codeUnits.fold(0, (prev, elem) => prev + elem);
    return colors[hash % colors.length];
  }

  String _formatDate(String dateString) {
    if (dateString.isEmpty) return '';
    try {
      final date = DateTime.parse(dateString).toLocal();
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inSeconds < 60) {
        return 'now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m';
      } else if (now.day == date.day &&
          now.month == date.month &&
          now.year == date.year) {
        return '${difference.inHours}h';
      } else {
        final yesterday = DateTime(now.year, now.month, now.day - 1);
        final targetDate = DateTime(date.year, date.month, date.day);

        if (targetDate == yesterday) {
          return 'Yesterday';
        } else {
          final days = difference.inDays;
          if (days > 0 && days < 7) {
            return '${days}d';
          } else {
            return '${date.day}/${date.month}/${date.year}';
          }
        }
      }
    } catch (e) {
      return '';
    }
  }
}

class _ChatSkeleton extends StatelessWidget {
  const _ChatSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 120),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 6, // show 6 skeleton items
      itemBuilder: (context, index) {
        return Container(
          margin: EdgeInsets.only(bottom: 12),
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Image Skeleton
              _Shimmer(width: 70, height: 70, radius: 12),
              SizedBox(width: 14),
              // Content Skeleton
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _Shimmer(width: double.infinity, height: 16),
                        ),
                        SizedBox(width: 10),
                        _Shimmer(width: 40, height: 12),
                      ],
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        _Shimmer(width: 60, height: 14),
                        SizedBox(width: 10),
                        _Shimmer(width: 50, height: 14, radius: 12),
                      ],
                    ),
                    SizedBox(height: 14),
                    Row(
                      children: [
                        _Shimmer(width: 20, height: 20, radius: 10),
                        SizedBox(width: 6),
                        _Shimmer(width: 80, height: 12),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Shimmer extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const _Shimmer({this.width, required this.height, this.radius = 8});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.borderOutlineColor,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
