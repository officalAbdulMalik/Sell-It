import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/features/chat/presentation/bloc/inbox_bloc/inbox_bloc.dart';
import 'package:cell_it/features/chat/presentation/bloc/inbox_bloc/inbox_state.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_item_widget.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_skeleton.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_utils.dart';
import 'package:cell_it/features/chat/presentation/widgets/grouped_chat_item_widget.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class InboxListView extends StatelessWidget {
  final InboxBloc inboxBloc;
  final int selectedTabIndex;
  final Set<String> onlineUserIds;
  final Map<String, int> liveUnreadCounts;
  final bool isTablet;
  final String? selectedAdId;
  final void Function(
    String adId,
    String sellerName,
    String? roomId,
    String? otherUserId,
  )
  onChatSelected;
  final void Function(
    String adId,
    String sellerName,
    String? roomId,
    String? otherUserId,
  )?
  onAutoSelectFirst;

  const InboxListView({
    super.key,
    required this.inboxBloc,
    required this.selectedTabIndex,
    required this.onlineUserIds,
    required this.liveUnreadCounts,
    required this.onChatSelected,
    this.isTablet = false,
    this.selectedAdId,
    this.onAutoSelectFirst,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: inboxBloc,
      child: BlocBuilder<InboxBloc, InboxState>(
        builder: (context, state) {
          if (state is InboxLoading) {
            return const ChatSkeleton();
          } else if (state is InboxInitial || state is InboxFailure) {
            return SizedBox(
              height: MediaQuery.of(context).size.height * 0.5,
              child: Center(
                child: Text(
                  context.l10n.noConversationsYet,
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
              } catch (_) {}
            }

            final inboxes = allInboxes.where((inbox) {
              if (inbox.lastMessage.trim().isEmpty) return false;
              if (myUserId.isEmpty) return true;
              final isSelling = inbox.sellerId == myUserId;
              if (selectedTabIndex == 1) return !isSelling; // Buying
              if (selectedTabIndex == 2) return isSelling; // Selling
              return true; // All
            }).toList();

            if (isTablet && selectedAdId == null && inboxes.isNotEmpty) {
              final firstInbox = inboxes.first;
              final isSelling = firstInbox.sellerId == myUserId;
              final otherName = isSelling
                  ? firstInbox.buyerName
                  : firstInbox.sellerName;
              final otherUserId = isSelling
                  ? firstInbox.buyerId
                  : firstInbox.sellerId;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (selectedAdId == null && onAutoSelectFirst != null) {
                  onAutoSelectFirst!(
                    firstInbox.adId,
                    otherName,
                    firstInbox.id,
                    otherUserId,
                  );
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
                    context.l10n.noConversationsYet,
                    style: AppTextStyles.bodyMedium17.copyWith(
                      color: AppColors.subtitleTextColor,
                    ),
                  ),
                ),
              );
            }

            final isTabletDevice = isTablet || Responsive.isTablet(context);
            final padding = EdgeInsets.fromLTRB(
              isTabletDevice ? 0 : 16.sp,
              10.sp,
              isTabletDevice ? 0 : 16.sp,
              120.sp,
            );

            // In Buying tab, render each conversation as an individual card
            if (selectedTabIndex == 1) {
              return ListView.builder(
                padding: padding,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: inboxes.length,
                itemBuilder: (context, index) {
                  final inbox = inboxes[index];
                  final isSelling = inbox.sellerId == myUserId;
                  final otherName = isSelling
                      ? inbox.buyerName
                      : inbox.sellerName;
                  final initial = ChatUtils.getUserInitials(otherName);
                  final avatarColor = ChatUtils.getAvatarColor(otherName);
                  final totalUnread = ChatUtils.getParsedUnread(
                    inbox,
                    myUserId,
                    isSelling,
                    liveUnreadCounts,
                  );
                  final otherUserId = isSelling
                      ? inbox.buyerId
                      : inbox.sellerId;

                  final chatItemData = ChatItemData(
                    imageUrl: inbox.adImage,
                    title: inbox.suggestedTitle,
                    price: inbox.price,
                    category: inbox.category,
                    userName: otherName.isEmpty ? context.l10n.user : otherName,
                    userInitials: initial,
                    avatarColor: avatarColor,
                    isOnline: onlineUserIds.contains(otherUserId),
                    time: ChatUtils.formatDate(inbox.lastMessageTime),
                    unreadCount: totalUnread,
                  );

                  return ChatItemWidget(
                    data: chatItemData,
                    adId: inbox.adId,
                    roomId: inbox.id,
                    otherUserId: otherUserId,
                    onChatSelected: onChatSelected,
                  );
                },
              );
            }

            return ListView.builder(
              padding: padding,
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
                  final initial = ChatUtils.getUserInitials(otherName);
                  final avatarColor = ChatUtils.getAvatarColor(otherName);
                  final totalUnread = ChatUtils.getParsedUnread(
                    inbox,
                    myUserId,
                    isSelling,
                    liveUnreadCounts,
                  );
                  final otherUserId = isSelling
                      ? inbox.buyerId
                      : inbox.sellerId;

                  final chatItemData = ChatItemData(
                    imageUrl: inbox.adImage,
                    title: inbox.suggestedTitle,
                    price: inbox.price,
                    category: inbox.category,
                    userName: otherName.isEmpty ? context.l10n.user : otherName,
                    userInitials: initial,
                    avatarColor: avatarColor,
                    isOnline: onlineUserIds.contains(otherUserId),
                    time: ChatUtils.formatDate(inbox.lastMessageTime),
                    unreadCount: totalUnread,
                  );

                  return ChatItemWidget(
                    data: chatItemData,
                    adId: inbox.adId,
                    roomId: inbox.id,
                    otherUserId: otherUserId,
                    onChatSelected: onChatSelected,
                  );
                } else {
                  final firstInbox = adInboxes.first;
                  final threads = adInboxes.map((inbox) {
                    final isSelling = inbox.sellerId == myUserId;
                    final otherName = isSelling
                        ? inbox.buyerName
                        : inbox.sellerName;
                    final initial = ChatUtils.getUserInitials(otherName);
                    final avatarColor = ChatUtils.getAvatarColor(otherName);
                    final totalUnread = ChatUtils.getParsedUnread(
                      inbox,
                      myUserId,
                      isSelling,
                      liveUnreadCounts,
                    );
                    final otherId = isSelling ? inbox.buyerId : inbox.sellerId;

                    return ThreadItemData(
                      adId: inbox.adId,
                      roomId: inbox.id,
                      otherUserId: otherId,
                      userName: otherName.isEmpty
                          ? context.l10n.user
                          : otherName,
                      userInitials: initial,
                      avatarColor: avatarColor,
                      isOnline: onlineUserIds.contains(otherId),
                      lastMessage: inbox.lastMessage ?? '',
                      time: ChatUtils.formatDate(inbox.lastMessageTime),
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
                    onThreadSelected: onChatSelected,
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
}
