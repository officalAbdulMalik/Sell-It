import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/chat/presentation/pages/conversation_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ThreadItemData {
  final String userName;
  final String userInitials;
  final Color avatarColor;
  final bool isOnline;
  final String lastMessage;
  final String time;
  final int unreadCount;

  const ThreadItemData({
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

  const GroupedChatItemWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          // Header (Product Details)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: Image.asset(
                  data.imageUrl,
                  width: 60.w,
                  height: 60.w,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 60.w,
                      height: 60.w,
                      color: AppColors.ScrollColor,
                    );
                  },
                ),
              ),
              SizedBox(width: 14.w),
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
                              fontSize: 15.sp,
                              overflow: TextOverflow.ellipsis,
                            ),
                            maxLines: 1,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.colorWith10Opacity,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Text(
                            '${data.chatCount} chats',
                            style: AppTextStyles.title3.copyWith(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      data.priceAndCategory,
                      style: AppTextStyles.title3.copyWith(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Threads
          ...data.threads.asMap().entries.map((entry) {
            final index = entry.key;
            final thread = entry.value;
            final isLast = index == data.threads.length - 1;

            return Column(
              children: [
                Divider(
                  color: AppColors.ScrollColor,
                  height: 24.h,
                  thickness: 1,
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute(
                        builder: (context) => ConversationScreen(
                          adId: "",
                          sellerName: thread.userName,
                        ),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      // Avatar with online status
                      Stack(
                        children: [
                          Container(
                            width: 42.w,
                            height: 42.w,
                            decoration: BoxDecoration(
                              color: thread.avatarColor,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              thread.userInitials,
                              style: AppTextStyles.title1.copyWith(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              width: 12.w,
                              height: 12.w,
                              decoration: BoxDecoration(
                                color: thread.isOnline
                                    ? const Color(0xFF10B981) // Green
                                    : const Color(0xFFA1A1AA), // Grey
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.whiteColor,
                                  width: 2.w,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(width: 12.w),
                      // Name and Message
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              thread.userName,
                              style: AppTextStyles.title2.copyWith(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              thread.lastMessage,
                              style: AppTextStyles.descriptions.copyWith(
                                fontSize: 13.sp,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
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
                              fontSize: 11.sp,
                              fontWeight: thread.unreadCount > 0
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 6.h),
                          if (thread.unreadCount > 0)
                            Container(
                              padding: EdgeInsets.all(6.w),
                              decoration: BoxDecoration(
                                color: AppColors.stepperTextColor,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                thread.unreadCount.toString(),
                                style: AppTextStyles.title1.copyWith(
                                  fontSize: 10.sp,
                                ),
                              ),
                            )
                          else
                            SizedBox(
                              height: 22.w,
                            ), // Placeholder to keep alignment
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
