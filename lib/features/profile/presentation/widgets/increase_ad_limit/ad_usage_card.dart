import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/l10n/app_localizations.dart';

class AdUsageCard extends StatelessWidget {
  const AdUsageCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderOutlineColor),
        boxShadow: [
          BoxShadow(
            color: AppColors.blackColor.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.adUsageTitle,
                style: AppTextStyles.buttonText.copyWith(
                  fontSize: 13.sp,
                  color: AppColors.subtitleTextColor,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.sp, vertical: 4.sp),
                decoration: BoxDecoration(
                  color: AppColors.redColor1.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6.sp,
                      height: 6.sp,
                      decoration: const BoxDecoration(
                        color: AppColors.redColor1,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 4.sp),
                    Text(
                      l10n.limitReached,
                      style: AppTextStyles.title4.copyWith(
                        fontSize: 11.sp,
                        color: AppColors.redColor1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14.sp),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('10', style: AppTextStyles.title11),
              Text(l10n.outOfTenAdsUsed, style: AppTextStyles.bodyMedium21),
            ],
          ),
          SizedBox(height: 4.sp),
          Text(
            l10n.zeroAdsRemaining,
            style: AppTextStyles.bodyMedium21.copyWith(
              fontSize: 13.sp,
              color: AppColors.redColor1,
            ),
          ),
          SizedBox(height: 14.sp),
          Container(
            height: 8.sp,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4.r),
              gradient: const LinearGradient(
                colors: [Color(0xFFFFA771), AppColors.redColor1],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
