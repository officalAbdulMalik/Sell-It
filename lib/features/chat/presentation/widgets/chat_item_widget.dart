import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/utils/responsive.dart';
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
    final isTablet = Responsive.isTablet(context);
    final imgSize = isTablet ? 64.sp : 62.sp;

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
        margin: EdgeInsets.only(bottom: isTablet ? 10.sp : 12.sp),
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 12.sp : 10.sp,
          vertical: isTablet ? 12.sp : 14.sp,
        ),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(isTablet ? 14.r : 20.r),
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
                       // fit: BoxFit.cover,
                      ),
                    )
                  : Image.asset(
                      data.imageUrl.isEmpty
                          ? AppImages.notfound
                          : data.imageUrl,
                      width: imgSize,
                      height: imgSize,
                     // fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: imgSize,
                          height: imgSize,
                          color: AppColors.ScrollColor,
                        );
                      },
                    ),
            ),
            SizedBox(width: isTablet ? 12.sp : 10.sp),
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
                            fontSize: isTablet ? 14.sp : 13.sp,
                            overflow: TextOverflow.ellipsis,
                          ),
                          maxLines: 1,
                        ),
                      ),
                      SizedBox(width: 4.sp),
                      Text(
                        data.time,
                        style: AppTextStyles.title5.copyWith(
                          color: AppColors.timeTextColor,
                          fontSize: isTablet ? 11.sp : 11.sp,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.sp),
                  // Price and Category
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          data.price,
                          style: AppTextStyles.title3.copyWith(
                            fontSize: isTablet ? 14.sp : 13.sp,
                            color: AppColors.stepperTextColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 6.sp),
                      Flexible(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 8.sp : 8.sp,
                            vertical: 2.sp,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.colorWith10Opacity,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Text(
                            data.category,
                            style: AppTextStyles.title3.copyWith(
                              fontSize: isTablet ? 11.sp : 10.sp,
                              fontWeight: FontWeight.w400,
                              color: AppColors.stepperTextColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6.sp),
                  // User Info and Badge
                  Row(
                    children: [
                      // Avatar
                      Container(
                        width: isTablet ? 24.sp : 22.sp,
                        height: isTablet ? 24.sp : 22.sp,
                        decoration: BoxDecoration(
                          color: data.avatarColor,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          data.userInitials,
                          style: AppTextStyles.title1.copyWith(
                            fontSize: isTablet ? 11.sp : 8.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SizedBox(width: 6.sp),
                      // Name
                      Expanded(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                data.userName,
                                style: AppTextStyles.title3.copyWith(
                                  fontSize: isTablet ? 12.sp : 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.dotsColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (data.isOnline) ...[
                              SizedBox(width: 4.sp),
                              Container(
                                width: isTablet ? 8.sp : 8.sp,
                                height: isTablet ? 8.sp : 8.sp,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF22C55E),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(width: 4.sp),
                      // Unread Badge
                      if (data.unreadCount > 0)
                        Container(
                          width: isTablet ? 22.sp : 22.sp,
                          height: isTablet ? 22.sp : 22.sp,
                          decoration: BoxDecoration(
                            color: AppColors.stepperTextColor,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            data.unreadCount.toString(),
                            style: AppTextStyles.title1.copyWith(
                              fontSize: isTablet ? 11.sp : 11.sp,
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
