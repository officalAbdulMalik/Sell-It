import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LinkedAccountCard extends StatelessWidget {
  final String iconPath;
  final String title;
  final String subtitle;
  final String buttonText;
  final VoidCallback onButtonTap;

  const LinkedAccountCard({
    super.key,
    required this.iconPath,
    required this.title,
    required this.subtitle,
    required this.buttonText,
    required this.onButtonTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.sp),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(iconPath, width: 32.sp, height: 32.sp),
          SizedBox(width: 12.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.profileTitle.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.sp),
                Text(
                  subtitle,
                  style: AppTextStyles.profileSubtitle.copyWith(
                    fontSize: 12.sp,
                    color: AppColors.subtitleTextColor,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.sp),
          InkWell(
            onTap: onButtonTap,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 8.sp),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.borderOutlineColor),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                buttonText,
                style: AppTextStyles.profileTitle.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.titleTextColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
