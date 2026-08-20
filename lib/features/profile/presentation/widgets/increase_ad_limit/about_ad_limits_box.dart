import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/l10n/app_localizations.dart';

class AboutAdLimitsBox extends StatelessWidget {
  const AboutAdLimitsBox({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: AppColors.containercolor, // Pale indigo
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(AppImages.adsLimit, height: 18.sp, width: 18.sp),
              SizedBox(width: 8.sp),
              Text(
                l10n.aboutAdLimitsTitle,
                style: AppTextStyles.profileTitle.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.limitColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.sp),
          Text(
            l10n.aboutAdLimitsDesc,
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
