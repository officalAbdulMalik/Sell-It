import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class SellerProfileCard extends StatelessWidget {
  final String userName;
  final String memberSince;
  final int listingCount;
  final bool isLive;
  final VoidCallback? onTap;

  const SellerProfileCard({
    super.key,
    required this.userName,
    this.memberSince = 'Jan 2022', // Default fallback
    this.listingCount = 47, // Default fallback
    this.isLive = false,
    this.onTap,
  });

  String _getInitials(String name) {
    if (name.isEmpty) return 'U';
    List<String> names = name.trim().split(' ');
    if (names.length > 1) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }

  String get _formattedMemberSince {
    try {
      final date = DateTime.parse(memberSince);
      return DateFormat('MMM yyyy').format(date);
    } catch (e) {
      return memberSince;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String displayName = userName.isNotEmpty ? userName : 'Unknown User';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(16.r),
        ),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  color: AppColors.stepperTextColor, // Indigo blue
                  borderRadius: BorderRadius.circular(12.r),
                ),
                alignment: Alignment.center,
                child: Text(
                  _getInitials(displayName),
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.whiteColor,
                  ),
                ),
              ),
              if (isLive)
                Positioned(
                  right: -2.w,
                  bottom: -2.h,
                  child: Container(
                    width: 14.w,
                    height: 14.w,
                    decoration: BoxDecoration(
                      color: AppColors.activeStatusColor, // Green dot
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
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(displayName, style: AppTextStyles.title3),
                SizedBox(height: 4.h),
                Text(
                  'Member since $_formattedMemberSince · $listingCount listings',
                  style: AppTextStyles.bodyMedium20,
                ),
              ],
            ),
          ),
        ],
      ),
    ));
  }
}
