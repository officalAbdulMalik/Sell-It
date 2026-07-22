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

  const ChatItemWidget({
    super.key,
    required this.data,
    required this.adId,
    this.roomId,
    this.otherUserId,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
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
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Product Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: data.imageUrl.startsWith('http')
                  ? CachedNetworkImage(
                      imageUrl: data.imageUrl,
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        width: 70,
                        height: 70,
                        color: AppColors.ScrollColor,
                      ),
                      errorWidget: (context, url, error) => Image.asset(
                        AppImages.appIcon,
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Image.asset(
                      data.imageUrl.isEmpty ? AppImages.appIcon : data.imageUrl,
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 70,
                          height: 70,
                          color: AppColors.ScrollColor,
                        );
                      },
                    ),
            ),
            SizedBox(width: 14),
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
                            fontSize: 15,
                            overflow: TextOverflow.ellipsis,
                          ),
                          maxLines: 1,
                        ),
                      ),
                      SizedBox(width: 8),
                      Text(
                        data.time,
                        style: AppTextStyles.descriptions.copyWith(
                          color: const Color(
                            0xFFA1A1AA,
                          ), // A slightly lighter grey for time
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  // Price and Category
                  Row(
                    children: [
                      Text(
                        data.price,
                        style: AppTextStyles.title3.copyWith(fontSize: 14),
                      ),
                      SizedBox(width: 10),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.colorWith10Opacity,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          data.category,
                          style: AppTextStyles.title3.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  // User Info and Badge
                  Row(
                    children: [
                      // Avatar
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: data.avatarColor,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          data.userInitials,
                          style: AppTextStyles.title1.copyWith(
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SizedBox(width: 6),
                      // Name
                      Text(
                        data.userName,
                        style: AppTextStyles.description.copyWith(
                          fontSize: 12,
                          color: AppColors.titleTextColor,
                        ),
                      ),
                      SizedBox(width: 4),
                      // Online Dot
                      if (data.isOnline)
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Color(0xFF10B981), // Green color
                            shape: BoxShape.circle,
                          ),
                        ),
                      const Spacer(),
                      // Unread Badge
                      if (data.unreadCount > 0)
                        Container(
                          padding: EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.stepperTextColor,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            data.unreadCount.toString(),
                            style: AppTextStyles.title1.copyWith(fontSize: 10),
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
