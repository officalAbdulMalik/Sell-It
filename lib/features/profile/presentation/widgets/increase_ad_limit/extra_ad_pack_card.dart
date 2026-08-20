import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/l10n/app_localizations.dart';

class ExtraAdPackCard extends StatelessWidget {
  const ExtraAdPackCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.stepperTextColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.stepperTextColor.withValues(alpha: 0.05),
            blurRadius: 24,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 16.sp, right: 16.sp, top: 16.sp),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      l10n.extraAdPack,
                      style: AppTextStyles.profileTitle.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.limitColor,
                      ),
                    ),
                    SizedBox(width: 3.sp),
                    Image.asset(AppImages.limit, height: 16.sp, width: 12.sp),
                  ],
                ),
                SizedBox(height: 5.sp),
                Text(
                  l10n.addMoreAdsSubtitle,
                  style: AppTextStyles.profileSubtitle.copyWith(
                    color: AppColors.subtitleTextColor,
                  ),
                ),
                SizedBox(height: 7.sp),
                Row(
                  children: [
                    Text(
                      '\$1,000',
                      style: AppTextStyles.profileTitle.copyWith(
                        fontSize: 25.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.limitColor,
                      ),
                    ),
                    SizedBox(width: 8.sp),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.sp, vertical: 4.sp),
                      decoration: BoxDecoration(
                        color: const Color(0xffECFDF5),
                        borderRadius: BorderRadius.circular(7.r),
                      ),
                      child: Text(
                        l10n.oneTime,
                        style: AppTextStyles.cardText3.copyWith(
                          fontWeight: FontWeight.w600,
                          color: const Color(0xff17B26A),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 7.sp),
                Text(
                  l10n.lifetimeValidity,
                  style: AppTextStyles.profileSubtitle.copyWith(
                    color: AppColors.adsTextColor,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.sp),
          Divider(color: AppColors.borderOutlineColor, height: 1),
          SizedBox(height: 7.sp),
          Padding(
            padding: EdgeInsets.only(left: 16.sp, right: 16.sp, bottom: 16.sp),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCheckItem(l10n.additionalAdsCheck1),
                      SizedBox(height: 8.sp),
                      _buildCheckItem(l10n.additionalAdsCheck2),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCheckItem(l10n.additionalAdsCheck3),
                      SizedBox(height: 8.sp),
                      _buildCheckItem(l10n.additionalAdsCheck4),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckItem(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(4.sp),
          decoration: const BoxDecoration(
            color: Color(0xffECFDF5),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check,
            color: AppColors.greenCheckColor,
            size: 12.sp,
          ),
        ),
        SizedBox(width: 7.sp),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyMedium10.copyWith(
              color: AppColors.limitColor,
            ),
          ),
        ),
      ],
    );
  }
}
