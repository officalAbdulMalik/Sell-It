import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdDescription extends StatelessWidget {
  const AdDescription({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Description',
            style: AppTextStyles.title2.copyWith(
              fontSize: 13.sp,
              color: AppColors.blackTextColor,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            'Selling my personal MacBook Pro 16" with M3 Pro chip — purchased directly from Apple in December 2023. My daily driver for video editing and software development, performing flawlessly.',
            style: AppTextStyles.bodyMedium19,
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Text(
                'Read more',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.stepperTextColor,
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.stepperTextColor,
                size: 19.sp,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
