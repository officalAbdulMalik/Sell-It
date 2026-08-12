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
import 'dart:convert';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/features/chat/presentation/pages/conversation_screen.dart';

import 'package:cell_it/features/search/presentation/pages/search_screen.dart';
import 'package:cell_it/features/home/presentation/widgets/tablet_navigation_bar.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';
import 'package:cell_it/features/home/presentation/widgets/home_top_bar.dart';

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

  @override
  void initState() {
    super.initState();
    _inboxBloc = InboxBloc()..add(GetInboxRequested(filter: 'all'));
    _searchController.addListener(() {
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

  @override
  void dispose() {
    _searchController.dispose();
    _tabletGlobalSearchController.dispose();
    _inboxBloc.close();
    super.dispose();
  }

  void _onTabChanged(int index) {
    setState(() => _selectedTabIndex = index);
    final filter = _getFilterString();
    _inboxBloc.add(
      GetInboxRequested(filter: filter, searchQuery: _searchController.text),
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
        appBar: Responsive.isTablet(context) ? const HomeTopBar() : null,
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
          SizedBox(height: 15.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: ChatTabBar(
              selectedIndex: _selectedTabIndex,
              onTabChanged: _onTabChanged,
            ),
          ),
          SizedBox(height: 8.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: CustomSearchTextField(
              imagePath: AppImages.searchIcon,
              searchController: _searchController,
              hintText: 'Search Conversations',
            ),
          ),
          SizedBox(height: 10.h),
          _buildInboxList(),
        ],
      ),
    );
  }

  Widget _buildTabletLayout(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(33.w, 17.h, 34.w, 10.h),
      child: Column(
        children: [
          CustomSearchTextField(
            imagePath: AppImages.searchIcon,
            searchController: _tabletGlobalSearchController,
            hintText: 'Search for products',
            readOnly: true,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              );
            },
          ),
          SizedBox(height: 15.h),
          TabletNavigationBar(
            activeIndex: 1, // Chat is active
            onHomeTap: () => widget.onNavigateTab?.call(0),
            onChatTap: () => widget.onNavigateTab?.call(1),
            onMyAdsTap: () => widget.onNavigateTab?.call(3),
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
          SizedBox(height: 15.h),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 300.w,
                  child: Column(
                    children: [
                      CustomSearchTextField(
                        imagePath: AppImages.searchIcon,
                        searchController: _searchController,
                        hintText: 'Search Conversations',
                      ),
                      SizedBox(height: 8.h),
                      ChatTabBar(
                        selectedIndex: _selectedTabIndex,
                        onTabChanged: _onTabChanged,
                      ),
                      SizedBox(height: 10.h),
                      Expanded(
                        child: SingleChildScrollView(
                          child: _buildInboxList(isTablet: true),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 15.w),
                Expanded(
                  child: _selectedAdId == null
                      ? _buildPlaceholder()
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(20.r),
                          child: ConversationScreen(
                            key: ValueKey(_selectedRoomId ?? _selectedAdId),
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
              height: 60.h,
              width: 60.w,
              color: AppColors.primaryColor,
            ),
            SizedBox(height: 16.h),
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
          if (state is InboxLoading || state is InboxInitial) {
            return const _ChatSkeleton();
          } else if (state is InboxFailure) {
            return Center(child: Text(state.message));
          } else if (state is InboxLoaded) {
            final inboxes = state.inboxList;

            if (inboxes.isEmpty) {
              return SizedBox(
                height: isTablet ? 400.h : MediaQuery.of(context).size.height * 0.5,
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

            return ListView.builder(
              padding: isTablet
                  ? EdgeInsets.only(bottom: 20.h)
                  : EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 120.h),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: inboxes.length,
              itemBuilder: (context, index) {
                final inbox = inboxes[index];

                final userStr = SharedPref.instance.getUser();
                String myUserId = '';
                if (userStr != null && userStr.isNotEmpty) {
                  try {
                    myUserId = jsonDecode(userStr)['_id'] ?? '';
                  } catch (e) {}
                }

                final isSelling = inbox.sellerId == myUserId;
                final otherName = isSelling
                    ? inbox.buyerName
                    : inbox.sellerName;
                final initial = otherName.isNotEmpty
                    ? otherName[0].toUpperCase()
                    : 'U';

                final chatItemData = ChatItemData(
                  imageUrl: inbox.adImage,
                  title: inbox.suggestedTitle,
                  price: inbox.price,
                  category: inbox.category,
                  userName: otherName.isEmpty ? 'User' : otherName,
                  userInitials: initial,
                  avatarColor: const Color(0xFF8B5CF6),
                  isOnline: false, // For now
                  time: _formatDate(inbox.lastMessageTime),
                  unreadCount: 0,
                );

                return ChatItemWidget(
                  data: chatItemData,
                  adId: inbox.adId,
                  roomId: inbox.id,
                  otherUserId: isSelling ? inbox.buyerId : inbox.sellerId,
                  onChatSelected: isTablet
                      ? (adId, sellerName, roomId, otherUserId) {
                          setState(() {
                            _selectedAdId = adId;
                            _selectedSellerName = sellerName;
                            _selectedRoomId = roomId;
                            _selectedOtherUserId = otherUserId;
                          });
                        }
                      : null,
                );
              },
            );
          }
          return const SizedBox();
        },
      ),
    );
  }

  String _formatDate(String dateString) {
    if (dateString.isEmpty) return '';
    try {
      final date = DateTime.parse(dateString).toLocal();
      return '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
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
