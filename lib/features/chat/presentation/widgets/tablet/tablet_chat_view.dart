import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/features/chat/presentation/bloc/inbox_bloc/inbox_bloc.dart';
import 'package:cell_it/features/chat/presentation/pages/conversation_screen.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_placeholder.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_tab_bar.dart';
import 'package:cell_it/features/chat/presentation/widgets/inbox_list_view.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/home/presentation/widgets/home_top_bar.dart';
import 'package:cell_it/features/home/presentation/widgets/tablet_navigation_bar.dart';
import 'package:cell_it/features/search/presentation/pages/search_screen.dart';

class TabletChatView extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;
  final TextEditingController tabletGlobalSearchController;
  final TextEditingController searchController;
  final int selectedTabIndex;
  final ValueChanged<int> onTabChanged;
  final InboxBloc inboxBloc;
  final Set<String> onlineUserIds;
  final Map<String, int> liveUnreadCounts;
  final String? selectedAdId;
  final String? selectedSellerName;
  final String? selectedRoomId;
  final String? selectedOtherUserId;
  final void Function(
    String adId,
    String sellerName,
    String? roomId,
    String? otherUserId,
  ) onChatSelected;
  final void Function(
    String adId,
    String sellerName,
    String? roomId,
    String? otherUserId,
  ) onAutoSelectFirst;

  const TabletChatView({
    super.key,
    required this.onNavigateTab,
    required this.tabletGlobalSearchController,
    required this.searchController,
    required this.selectedTabIndex,
    required this.onTabChanged,
    required this.inboxBloc,
    required this.onlineUserIds,
    required this.liveUnreadCounts,
    required this.selectedAdId,
    required this.selectedSellerName,
    required this.selectedRoomId,
    required this.selectedOtherUserId,
    required this.onChatSelected,
    required this.onAutoSelectFirst,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        HomeTopBar(
          onAvatarTap: () => onNavigateTab(4),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.sp, 16.sp, 16.sp, 10.sp),
            child: Column(
              children: [
                CustomSearchTextField(
                  imagePath: AppImages.searchIcon,
                  searchController: tabletGlobalSearchController,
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
                  onHomeTap: () => onNavigateTab(0),
                  onChatTap: () => onNavigateTab(1),
                  onMyAdsTap: () => onNavigateTab(3),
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
                              searchController: searchController,
                              hintText: 'Search Conversations',
                            ),
                            SizedBox(height: 8.sp),
                            ChatTabBar(
                              selectedIndex: selectedTabIndex,
                              onTabChanged: onTabChanged,
                            ),
                            SizedBox(height: 10.sp),
                            Expanded(
                              child: SingleChildScrollView(
                                child: InboxListView(
                                  inboxBloc: inboxBloc,
                                  selectedTabIndex: selectedTabIndex,
                                  onlineUserIds: onlineUserIds,
                                  liveUnreadCounts: liveUnreadCounts,
                                  isTablet: true,
                                  selectedAdId: selectedAdId,
                                  onChatSelected: onChatSelected,
                                  onAutoSelectFirst: onAutoSelectFirst,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 12.sp),
                      Expanded(
                        flex: 14,
                        child: selectedAdId == null
                            ? const ChatPlaceholder()
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(20.r),
                                child: ConversationScreen(
                                  key: ValueKey(
                                    selectedRoomId ?? selectedAdId,
                                  ),
                                  adId: selectedAdId!,
                                  sellerName: selectedSellerName ?? '',
                                  roomId: selectedRoomId,
                                  otherUserId: selectedOtherUserId,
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
}
