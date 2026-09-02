import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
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
    final imgSize = isTablet ? 72.sp : 68.sp;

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
          horizontal: isTablet ? 14.sp : 12.sp,
          vertical: isTablet ? 12.sp : 12.sp,
        ),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(isTablet ? 16.r : 18.r),
          boxShadow: [
            BoxShadow(
              color: const Color(0x0A09101D),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Product Image Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(14.r),
              child: data.imageUrl.startsWith('http')
                  ? CachedNetworkImage(
                      imageUrl: data.imageUrl,
                      width: imgSize,
                      height: imgSize,
                      fit: BoxFit.cover,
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
            SizedBox(width: isTablet ? 14.sp : 12.sp),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Row 1: Title and Time
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          data.title,
                          style: TextStyle(
                            fontSize: isTablet ? 15.sp : 14.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF111827),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 8.sp),
                      Text(
                        data.time,
                        style: TextStyle(
                          color: const Color(0xFF9CA3AF),
                          fontSize: isTablet ? 12.sp : 11.5.sp,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.sp),
                  // Row 2: Price and Category Pill
                  Row(
                    children: [
                      if (data.price.isNotEmpty)
                        Flexible(
                          child: Text(
                            data.price,
                            style: TextStyle(
                              fontSize: isTablet ? 14.5.sp : 14.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF3B82F6),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      if (data.category.isNotEmpty) ...[
                        if (data.price.isNotEmpty) SizedBox(width: 8.sp),
                        Flexible(
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.sp,
                              vertical: 2.5.sp,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEEF2FF),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Text(
                              data.category,
                              style: TextStyle(
                                fontSize: isTablet ? 11.5.sp : 11.sp,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF4F46E5),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 6.sp),
                  // Row 3: User Info and Unread Badge
                  Row(
                    children: [
                      // User Avatar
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
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 10.sp : 9.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SizedBox(width: 6.sp),
                      // User Name
                      Flexible(
                        child: Text(
                          data.userName,
                          style: TextStyle(
                            fontSize: isTablet ? 13.sp : 12.5.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF374151),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (data.isOnline) ...[
                        SizedBox(width: 6.sp),
                        Container(
                          width: 6.5.sp,
                          height: 6.5.sp,
                          decoration: const BoxDecoration(
                            color: Color(0xFF22C55E),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                      const Spacer(),
                      // Unread Badge
                      if (data.unreadCount > 0)
                        Container(
                          width: isTablet ? 22.sp : 20.sp,
                          height: isTablet ? 22.sp : 20.sp,
                          decoration: const BoxDecoration(
                            color: Color(0xFF3B82F6),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            data.unreadCount.toString(),
                            style: TextStyle(
                              fontSize: isTablet ? 11.sp : 10.5.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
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
