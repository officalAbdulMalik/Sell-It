import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/widgets/bottom_sheets/help_center_bottom_sheet.dart';
import 'package:cell_it/core/services/notification_service.dart';
import 'package:cell_it/features/notifications/data/models/notification_model.dart';
import 'package:cell_it/features/notifications/presentation/bloc/notification_bloc.dart';
import 'package:cell_it/features/notifications/presentation/bloc/notification_event.dart';
import 'package:cell_it/features/notifications/presentation/bloc/notification_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:shimmer/shimmer.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class NotificationsBottomSheet extends StatelessWidget {
  const NotificationsBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return const _NotificationsBottomSheetView();
  }
}

class _NotificationsBottomSheetView extends StatefulWidget {
  const _NotificationsBottomSheetView();

  @override
  State<_NotificationsBottomSheetView> createState() =>
      _NotificationsBottomSheetViewState();
}

class _NotificationsBottomSheetViewState
    extends State<_NotificationsBottomSheetView> {
  bool _isNavigating = false;

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    final content = Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: isTablet
            ? BorderRadius.circular(24.r)
            : BorderRadius.vertical(top: Radius.circular(38.r)),
      ),
      child: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: BlocBuilder<NotificationBloc, NotificationState>(
              builder: (context, state) {
                if (state.status == NotificationStatus.loading) {
                  return _buildShimmerList();
                }

                if (state.notifications.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: state.notifications.length,
                  separatorBuilder: (context, index) {
                    // Check if date changed between items to show section header
                    final curr = state.notifications[index];
                    final next = index + 1 < state.notifications.length
                        ? state.notifications[index + 1]
                        : null;

                    bool shouldShowHeader = false;
                    String headerText = '';

                    if (next != null) {
                      if (_isToday(curr.createdAt) &&
                          !_isToday(next.createdAt) &&
                          _isYesterday(next.createdAt)) {
                        shouldShowHeader = true;
                        headerText = context.l10n.yesterdayHeader;
                      } else if (_isYesterday(curr.createdAt) &&
                          !_isYesterday(next.createdAt)) {
                        shouldShowHeader = true;
                        headerText = context.l10n.earlierHeader;
                      }
                    }

                    return Column(
                      children: [
                        _buildDivider(),
                        if (shouldShowHeader) _buildSectionHeader(headerText),
                      ],
                    );
                  },
                  itemBuilder: (context, index) {
                    final item = state.notifications[index];

                    Widget listItem = _buildNotificationItem(context, item);

                    // Add TODAY header for the very first item if it's today
                    if (index == 0) {
                      if (_isToday(item.createdAt)) {
                        listItem = Column(
                          children: [
                            _buildSectionHeader(context.l10n.todayHeader),
                            listItem,
                          ],
                        );
                      } else if (_isYesterday(item.createdAt)) {
                        listItem = Column(
                          children: [
                            _buildSectionHeader(context.l10n.yesterdayHeader),
                            listItem,
                          ],
                        );
                      } else {
                        listItem = Column(
                          children: [
                            _buildSectionHeader(context.l10n.earlierHeader),
                            listItem,
                          ],
                        );
                      }
                    }

                    return listItem;
                  },
                );
              },
            ),
          ),
        ],
      ),
    );

    if (isTablet) {
      final screenSize = MediaQuery.of(context).size;
      final double dialogWidth = (screenSize.width * 0.78).clamp(480.0, 750.0);
      final double dialogHeight = (screenSize.height * 0.84).clamp(
        580.0,
        850.0,
      );

      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.pop(context),
        child: Material(
          color: Colors.transparent,
          child: Center(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              child: Container(
                width: dialogWidth,
                height: dialogHeight,
                margin: EdgeInsets.symmetric(
                  horizontal: 16.sp,
                  vertical: 16.sp,
                ),
                child: content,
              ),
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.pop(context),
      child: Padding(
        padding: EdgeInsets.only(top: 54.sp),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: SizedBox(
            height: double.infinity,
            width: double.infinity,
            child: content,
          ),
        ),
      ),
    );
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  bool _isYesterday(DateTime date) {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    return date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day;
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return '${diff.inDays ~/ 7}w';
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off_outlined,
            size: 50.sp,
            color: AppColors.cardLightTextColor,
          ),
          SizedBox(height: 16.sp),
          Text(
            context.l10n.noNotificationsYet,
            style: AppTextStyles.title.copyWith(
              fontSize: 22.sp,
              color: AppColors.blackTextColor,
            ),
          ),
          SizedBox(height: 8.sp),
          Text(
            context.l10n.notificationsShowUpHere,
            style: AppTextStyles.descriptions.copyWith(
              color: AppColors.cardLightTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerList() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: 6,
        itemBuilder: (context, index) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 16.sp),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48.sp,
                  height: 48.sp,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 12.sp),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 4.sp),
                      Container(
                        width: 150.sp,
                        height: 14.sp,
                        color: Colors.white,
                      ),
                      SizedBox(height: 8.sp),
                      Container(
                        width: double.infinity,
                        height: 12.sp,
                        color: Colors.white,
                      ),
                      SizedBox(height: 4.sp),
                      Container(
                        width: 200.sp,
                        height: 12.sp,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.sp),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SizedBox(height: 6.sp),
                    Container(width: 30.sp, height: 12.sp, color: Colors.white),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.sp, 11.sp, 16.sp, 16.sp),
      child: Column(
        children: [
          Container(
            width: 36.sp,
            height: 5.sp,
            margin: EdgeInsets.only(bottom: 16.sp),
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(100.r),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  BackIconWidget(),
                  SizedBox(width: 25.sp),
                  Text(
                    context.l10n.notifications,
                    style: AppTextStyles.headerText,
                  ),
                  SizedBox(width: 4.sp),
                  BlocBuilder<NotificationBloc, NotificationState>(
                    builder: (context, state) {
                      if (state.unreadCount == 0) {
                        return const SizedBox.shrink();
                      }
                      return Container(
                        width: 20.sp,
                        height: 20.sp,
                        decoration: const BoxDecoration(
                          color: AppColors.redColor,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${state.unreadCount}',
                          style: AppTextStyles.cardText1,
                        ),
                      );
                    },
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {
                  context.read<NotificationBloc>().add(MarkAllAsRead());
                },
                child: Text(
                  context.l10n.markAllRead,
                  style: AppTextStyles.buttonText4,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF8FAFC),
      padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 8.sp),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 12.sp,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF94A3B8),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(height: 1, thickness: 1, color: const Color(0xFFECEDF0));
  }

  Widget _buildNotificationItem(BuildContext context, NotificationModel item) {
    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        context.read<NotificationBloc>().add(DeleteNotification(item.id));
      },
      background: Container(
        color: AppColors.redColor,
        alignment: Alignment.centerRight,
        padding: EdgeInsets.symmetric(horizontal: 20.sp),
        child: Icon(Icons.delete_outline, color: Colors.white, size: 24.sp),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            if (_isNavigating) return;
            _isNavigating = true;

            print(
              '🔔 NOTIFICATION TAPPED type=${item.type} chatId=${item.chatId} senderId=${item.senderId}',
            );
            // Mark as read
            if (item.isUnread) {
              context.read<NotificationBloc>().add(MarkAsRead(item.id));
            }
            // Determine screen from type
            final isChatNotification =
                item.type == 'CHAT' || item.type == 'MESSAGE';
            final screen = isChatNotification ? 'ChatScreen' : '';

            // Close the bottom sheet first, then navigate
            Navigator.pop(context);
            await NotificationService().handleNotificationNavigation({
              'type': 'CHAT', // normalize to CHAT so the router picks it up
              'screen': screen,
              'senderId': item.senderId ?? '',
              'chatId': item.chatId ?? '',
              'sellerName': item.title,
              'adId': item.adId ?? '',
            });
          },
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 16.sp),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48.sp,
                  height: 48.sp,
                  decoration: BoxDecoration(
                    color: item.iconBgColor,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: item.iconType == NotificationIconType.text
                      ? Text(
                          item.iconText ?? '',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w700,
                            color: item.iconColor,
                          ),
                        )
                      : item.iconType == NotificationIconType.image &&
                            item.imagePath != null
                      ? Image.asset(
                          item.imagePath!,
                          color: item.iconColor,
                          width: 22.sp,
                          height: 22.sp,
                        )
                      : Icon(item.iconData, color: item.iconColor, size: 22.sp),
                ),
                SizedBox(width: 12.sp),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 4.sp),
                      Text(
                        item.title,
                        style: AppTextStyles.title2.copyWith(
                          fontSize: 14.sp,
                          color: AppColors.blackTextColor,
                          // fontWeight: item.isUnread
                          //     ? FontWeight.w800
                          //     : FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 4.sp),
                      Text(
                        item.subtitle,
                        style: AppTextStyles.bodyMedium19.copyWith(
                          fontSize: 11.7.sp,

                          fontWeight: item.isUnread
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                        maxLines: 2, // Modified for edge case constraints
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.sp),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SizedBox(height: 6.sp),
                    Text(
                      _formatTime(item.createdAt),
                      style: AppTextStyles.bodyMedium19.copyWith(
                        fontSize: 11.7.sp,
                        color: AppColors.cardLightTextColor,
                      ),
                    ),
                    if (item.isUnread) ...[
                      SizedBox(height: 8.sp),
                      Container(
                        width: 8.sp,
                        height: 8.sp,
                        decoration: BoxDecoration(
                          color: item
                              .iconColor, // Use dynamic color for unread indicator
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
