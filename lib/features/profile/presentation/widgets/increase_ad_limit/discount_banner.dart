import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DiscountBanner extends StatelessWidget {
  const DiscountBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.yellowColor, // Pale yellow
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Image.asset(AppImages.additionalAd, height: 22.h, width: 22.w),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Only Rs 100 per additional ad',
                  style: AppTextStyles.title8.copyWith(
                    fontSize: 14.sp,
                    color: AppColors.limitColor,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Transparent flat pricing — no surprises',
                  style: AppTextStyles.bodyMedium19.copyWith(
                    color: AppColors.subtitleTextColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
