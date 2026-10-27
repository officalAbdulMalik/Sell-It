import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/features/chat/presentation/pages/conversation_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:cell_it/features/chat/presentation/bloc/inbox_bloc/inbox_bloc.dart';
import 'package:cell_it/features/chat/presentation/bloc/inbox_bloc/inbox_event.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class ThreadItemData {
  final String adId;
  final String roomId;
  final String otherUserId;
  final String userName;
  final String userInitials;
  final Color avatarColor;
  final bool isOnline;
  final String lastMessage;
  final String time;
  final int unreadCount;

  const ThreadItemData({
    required this.adId,
    required this.roomId,
    required this.otherUserId,
    required this.userName,
    required this.userInitials,
    required this.avatarColor,
    required this.isOnline,
    required this.lastMessage,
    required this.time,
    required this.unreadCount,
  });
}

class GroupedChatItemData {
  final String imageUrl;
  final String title;
  final String priceAndCategory;
  final int chatCount;
  final List<ThreadItemData> threads;

  const GroupedChatItemData({
    required this.imageUrl,
    required this.title,
    required this.priceAndCategory,
    required this.chatCount,
    required this.threads,
  });
}

class GroupedChatItemWidget extends StatelessWidget {
  final GroupedChatItemData data;
  final Function(
    String adId,
    String sellerName,
    String? roomId,
    String? otherUserId,
  )?
  onThreadSelected;

  const GroupedChatItemWidget({
    super.key,
    required this.data,
    this.onThreadSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    final imgSize = isTablet ? 60.sp : 60.sp;

    return Container(
      margin: EdgeInsets.only(bottom: isTablet ? 10.sp : 12.sp),
      padding: EdgeInsets.all(isTablet ? 12.sp : 12.sp),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(isTablet ? 14.r : 16.r),
      ),
      child: Column(
        children: [
          // Header (Product Details)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: data.imageUrl.startsWith('http')
                    ? CachedNetworkImage(
                        imageUrl: data.imageUrl,
                        width: imgSize,
                        height: imgSize,
                        fit: BoxFit.cover,
                        fadeInDuration: Duration.zero,
                        fadeOutDuration: Duration.zero,
                        placeholderFadeInDuration: Duration.zero,
                        placeholder: (context, url) => Shimmer.fromColors(
                          baseColor: Colors.grey.withValues(alpha: 0.3),
                          highlightColor: Colors.grey.withValues(alpha: 0.1),
                          child: Container(
                            width: imgSize,
                            height: imgSize,
                            color: Colors.white,
                          ),
                        ),
                        errorWidget: (context, url, error) => Image.asset(
                          AppImages.notfound,
                          width: imgSize,
                          height: imgSize,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Image.asset(
                        data.imageUrl.isEmpty
                            ? AppImages.notfound
                            : data.imageUrl,
                        width: imgSize,
                        height: imgSize,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: imgSize,
                            height: imgSize,
                            color: AppColors.ScrollColor,
                          );
                        },
                      ),
              ),
              SizedBox(width: isTablet ? 12.sp : 14.sp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            data.title,
                            style: AppTextStyles.title2.copyWith(
                              fontSize: isTablet ? 15.sp : 15.sp,
                              overflow: TextOverflow.ellipsis,
                            ),
                            maxLines: 1,
                          ),
                        ),
                        SizedBox(width: 6.sp),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 8.sp : 10.sp,
                            vertical: isTablet ? 4.sp : 3.sp,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.stepperTextColor.withValues(
                              alpha: 0.19,
                            ),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Text(
                            context.l10n.chatsCount(data.chatCount),
                            style: AppTextStyles.title3.copyWith(
                              fontSize: isTablet ? 11.sp : 11.sp,
                              color: AppColors.stepperTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    //  SizedBox(height: 4.sp),
                    Text(
                      data.priceAndCategory,
                      style: AppTextStyles.title3.copyWith(
                        fontSize: isTablet ? 13.sp : 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Threads
          ...data.threads.asMap().entries.map((entry) {
            final thread = entry.value;

            return Column(
              children: [
                Divider(
                  color: AppColors.ScrollColor,
                  height: isTablet ? 20.sp : 24.sp,
                  thickness: 1,
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (onThreadSelected != null) {
                      onThreadSelected!(
                        thread.adId,
                        thread.userName,
                        thread.roomId,
                        thread.otherUserId,
                      );
                    } else {
                      Navigator.of(context, rootNavigator: true)
                          .push(
                            MaterialPageRoute(
                              builder: (context) => ConversationScreen(
                                adId: thread.adId,
                                sellerName: thread.userName,
                                roomId: thread.roomId,
                                otherUserId: thread.otherUserId,
                              ),
                            ),
                          )
                          .then((_) {
                            if (context.mounted) {
                              try {
                                context.read<InboxBloc>().add(
                                  GetInboxRequested(isSilent: true),
                                );
                              } catch (_) {}
                            }
                          });
                    }
                  },
                  child: Row(
                    children: [
                      // Avatar with online status
                      Stack(
                        children: [
                          Container(
                            width: isTablet ? 42.sp : 42.sp,
                            height: isTablet ? 42.sp : 42.sp,
                            decoration: BoxDecoration(
                              color: thread.avatarColor,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              thread.userInitials,
                              style: AppTextStyles.title1.copyWith(
                                fontSize: isTablet ? 14.sp : 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              width: isTablet ? 12.sp : 12.sp,
                              height: isTablet ? 12.sp : 12.sp,
                              decoration: BoxDecoration(
                                color: thread.isOnline
                                    ? const Color(0xFF10B981) // Green
                                    : const Color(0xFFA1A1AA), // Grey
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.whiteColor,
                                  width: isTablet ? 1.5.sp : 2.sp,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(width: isTablet ? 10.sp : 12.sp),
                      // Name and Message
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              thread.userName,
                              style: AppTextStyles.title2.copyWith(
                                fontSize: isTablet ? 14.sp : 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 2.sp),
                            Text(
                              thread.lastMessage,
                              style: AppTextStyles.descriptions.copyWith(
                                fontSize: isTablet ? 13.sp : 13.sp,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 4.sp),
                      // Time and Badge
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            thread.time,
                            style: AppTextStyles.descriptions.copyWith(
                              color: thread.unreadCount > 0
                                  ? AppColors.stepperTextColor
                                  : const Color(0xFFA1A1AA),
                              fontSize: isTablet ? 11.sp : 11.sp,
                              fontWeight: thread.unreadCount > 0
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 4.sp),
                          if (thread.unreadCount > 0)
                            Container(
                              width: isTablet ? 20.sp : 20.sp,
                              height: isTablet ? 20.sp : 20.sp,
                              decoration: BoxDecoration(
                                color: AppColors.stepperTextColor,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                thread.unreadCount.toString(),
                                style: AppTextStyles.title1.copyWith(
                                  fontSize: isTablet ? 10.sp : 10.sp,
                                ),
                              ),
                            )
                          else
                            SizedBox(height: isTablet ? 20.sp : 20.sp),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}
