import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/chat/presentation/bloc/inbox_bloc/inbox_bloc.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_header.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_tab_bar.dart';
import 'package:cell_it/features/chat/presentation/widgets/inbox_list_view.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class MobileChatView extends StatelessWidget {
  final int selectedTabIndex;
  final ValueChanged<int> onTabChanged;
  final TextEditingController searchController;
  final InboxBloc inboxBloc;
  final Set<String> onlineUserIds;
  final Map<String, int> liveUnreadCounts;
  final void Function(
    String adId,
    String sellerName,
    String? roomId,
    String? otherUserId,
  )
  onChatSelected;

  const MobileChatView({
    super.key,
    required this.selectedTabIndex,
    required this.onTabChanged,
    required this.searchController,
    required this.inboxBloc,
    required this.onlineUserIds,
    required this.liveUnreadCounts,
    required this.onChatSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const ChatHeader(),
          SizedBox(height: 15.sp),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.sp),
            child: ChatTabBar(
              selectedIndex: selectedTabIndex,
              onTabChanged: onTabChanged,
            ),
          ),
          SizedBox(height: 8.sp),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.sp),
            child: CustomSearchTextField(
              imagePath: AppImages.searchIcon,
              searchController: searchController,
              hintText: context.l10n.searchConversations,
            ),
          ),
          SizedBox(height: 10.sp),
          InboxListView(
            inboxBloc: inboxBloc,
            selectedTabIndex: selectedTabIndex,
            onlineUserIds: onlineUserIds,
            liveUnreadCounts: liveUnreadCounts,
            onChatSelected: onChatSelected,
          ),
        ],
      ),
    );
  }
}
