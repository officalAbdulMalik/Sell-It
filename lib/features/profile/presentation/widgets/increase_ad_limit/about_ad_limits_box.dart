import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AboutAdLimitsBox extends StatelessWidget {
  const AboutAdLimitsBox({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.containercolor, // Pale indigo
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(AppImages.adsLimit, height: 18.h, width: 18.w),
              SizedBox(width: 8.w),
              Text(
                'About ad limits',
                style: AppTextStyles.profileTitle.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.limitColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            'Ad limits keep the marketplace fair and listings high-quality. Upgrading lets active sellers list more without waiting — your extra ads activate instantly after payment and never expire.',
            style: AppTextStyles.profileSubtitle.copyWith(
              fontSize: 12.sp,
              color: AppColors.subtitleTextColor,
            ),
          ),
        ],
      ),
    );
  }
}
