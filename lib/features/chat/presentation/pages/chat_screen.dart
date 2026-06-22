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

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  int _selectedTabIndex = 1; // Default to Buying based on image
  final TextEditingController _searchController = TextEditingController();
  late InboxBloc _inboxBloc;

  @override
  void initState() {
    super.initState();
    _inboxBloc = InboxBloc()..add(GetInboxRequested(filter: 'buying'));
  }

  @override
  void dispose() {
    _searchController.dispose();
    _inboxBloc.close();
    super.dispose();
  }

  void _onTabChanged(int index) {
    setState(() => _selectedTabIndex = index);
    String filter = 'all';
    if (index == 1) filter = 'buying';
    if (index == 2) filter = 'selling';
    _inboxBloc.add(GetInboxRequested(filter: filter));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      body: Column(
        children: [
          const ChatHeader(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: ChatTabBar(
              selectedIndex: _selectedTabIndex,
              onTabChanged: _onTabChanged,
            ),
          ),
          SizedBox(height: 16.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: CustomSearchTextField(
              imagePath: AppImages.searchIcon,
              searchController: _searchController,
              hintText: 'Search Conversations',
            ),
          ),
          SizedBox(height: 16.h),
          Expanded(
            child: BlocProvider.value(
              value: _inboxBloc,
              child: BlocBuilder<InboxBloc, InboxState>(
                builder: (context, state) {
                  if (state is InboxLoading || state is InboxInitial) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: AppColors.stepperTextColor,
                      ),
                    );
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
                      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 120.h),
                      itemCount: inboxes.length,
                      itemBuilder: (context, index) {
                        final inbox = inboxes[index];

                        final chatItemData = ChatItemData(
                          imageUrl: '',
                          title: inbox.suggestedTitle,
                          price: '',
                          category: '',
                          userName: '',
                          userInitials: '',
                          avatarColor: Color(0xFF8B5CF6),
                          isOnline: false,
                          time: _formatDate(inbox.lastMessageTime),
                          unreadCount: 0,
                        );

                        return ChatItemWidget(
                          data: chatItemData,
                          adId: inbox.adId,
                          roomId: inbox.id,
                        );
                      },
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
          ),
        ],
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
