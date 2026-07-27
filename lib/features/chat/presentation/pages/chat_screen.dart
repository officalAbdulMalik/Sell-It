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

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  int _selectedTabIndex = 0; // Default to All
  final TextEditingController _searchController = TextEditingController();
  late InboxBloc _inboxBloc;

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
        body: SingleChildScrollView(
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
              BlocProvider.value(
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
                        return Center(
                          child: Text(
                            'No conversations yet.',
                            style: AppTextStyles.bodyMedium17.copyWith(
                              color: AppColors.subtitleTextColor,
                            ),
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 120.h),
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
                            otherUserId: isSelling
                                ? inbox.buyerId
                                : inbox.sellerId,
                          );
                        },
                      );
                    }
                    return const SizedBox();
                  },
                ),
              ),
            ],
          ),
        ),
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _Shimmer(width: 120, height: 16),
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
  final double width;
  final double height;
  final double radius;

  const _Shimmer({required this.width, required this.height, this.radius = 8});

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
