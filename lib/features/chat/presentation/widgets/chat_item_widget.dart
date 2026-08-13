import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/chat/presentation/pages/conversation_screen.dart';
import 'package:cell_it/features/chat/presentation/bloc/inbox_bloc/inbox_bloc.dart';
import 'package:cell_it/features/chat/presentation/bloc/inbox_bloc/inbox_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';

class ChatItemData {
  final String imageUrl;
  final String title;
  final String price;
  final String category;
  final String userName;
  final String userInitials;
  final Color avatarColor;
  final bool isOnline;
  final String time;
  final int unreadCount;

  const ChatItemData({
    required this.imageUrl,
    required this.title,
    required this.price,
    required this.category,
    required this.userName,
    required this.userInitials,
    required this.avatarColor,
    required this.isOnline,
    required this.time,
    required this.unreadCount,
  });
}

class ChatItemWidget extends StatelessWidget {
  final ChatItemData data;
  final String adId;
  final String? roomId;
  final String? otherUserId;
  final Function(
    String adId,
    String sellerName,
    String? roomId,
    String? otherUserId,
  )?
  onChatSelected;

  const ChatItemWidget({
    super.key,
    required this.data,
    required this.adId,
    this.roomId,
    this.otherUserId,
    this.onChatSelected,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (onChatSelected != null) {
          onChatSelected!(adId, data.userName, roomId, otherUserId);
        } else {
          Navigator.of(context, rootNavigator: true)
              .push(
                MaterialPageRoute(
                  builder: (context) => ConversationScreen(
                    adId: adId,
                    sellerName: data.userName,
                    roomId: roomId,
                    otherUserId: otherUserId,
                  ),
                ),
              )
              .then((_) {
                if (context.mounted) {
                  context.read<InboxBloc>().add(GetInboxRequested());
                }
              });
        }
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Product Image
            ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: data.imageUrl.startsWith('http')
                  ? CachedNetworkImage(
                      imageUrl: data.imageUrl,
                      width: 62.w,
                      height: 62.h,
                      fit: BoxFit.cover,
                      fadeInDuration: Duration.zero,
                      fadeOutDuration: Duration.zero,
                      placeholderFadeInDuration: Duration.zero,
                      placeholder: (context, url) => Shimmer.fromColors(
                        baseColor: Colors.grey.withValues(alpha: 0.3),
                        highlightColor: Colors.grey.withValues(alpha: 0.1),
                        child: Container(
                          width: 62.w,
                          height: 62.h,
                          color: Colors.white,
                        ),
                      ),
                      errorWidget: (context, url, error) => Image.asset(
                        AppImages.notfound,
                        width: 62.w,
                        height: 62.h,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Image.asset(
                      data.imageUrl.isEmpty
                          ? AppImages.notfound
                          : data.imageUrl,
                      width: 62.w,
                      height: 62.h,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 62.w,
                          height: 62.h,
                          color: AppColors.ScrollColor,
                        );
                      },
                    ),
            ),
            SizedBox(width: 10.w),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Title and Time
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          data.title,
                          style: AppTextStyles.title2.copyWith(
                            fontSize: 13.sp,
                            overflow: TextOverflow.ellipsis,
                          ),
                          maxLines: 1,
                        ),
                      ),
                      // SizedBox(width: 8),
                      Text(
                        data.time,
                        style: AppTextStyles.title5.copyWith(
                          color: AppColors.timeTextColor,
                          fontSize: 11.sp,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  // Price and Category
                  Row(
                    children: [
                      Text(
                        data.price,
                        style: AppTextStyles.title3.copyWith(
                          fontSize: 13.sp,
                          color: AppColors.stepperTextColor,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.colorWith10Opacity,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          data.category,
                          style: AppTextStyles.title3.copyWith(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w400,
                            color: AppColors.stepperTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 7.h),
                  // User Info and Badge
                  Row(
                    children: [
                      // Avatar
                      Container(
                        width: 22.w,
                        height: 22.w,
                        decoration: BoxDecoration(
                          color: data.avatarColor,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          data.userInitials,
                          style: AppTextStyles.title1.copyWith(
                            fontSize: 8.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      // Name
                      Text(
                        data.userName,
                        style: AppTextStyles.title3.copyWith(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.dotsColor,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      // Online Dot
                      if (data.isOnline)
                        Container(
                          width: 8.w,
                          height: 8.w,
                          decoration: BoxDecoration(
                            color: const Color(0xFF22C55E), // Green color
                            shape: BoxShape.circle,
                          ),
                        ),
                      const Spacer(),
                      // Unread Badge
                      if (data.unreadCount > 0)
                        Container(
                          width: 22.w,
                          height: 22.w,
                          decoration: BoxDecoration(
                            color: AppColors.stepperTextColor,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            data.unreadCount.toString(),
                            style: AppTextStyles.title1.copyWith(
                              fontSize: 11.sp,
                              color: AppColors.whiteColor,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
