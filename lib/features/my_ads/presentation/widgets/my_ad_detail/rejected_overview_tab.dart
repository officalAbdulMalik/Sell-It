import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:video_player/video_player.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_recommended_section.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/stat_data.dart';
import 'package:intl/intl.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class RejectedOverviewTab extends StatelessWidget {
  final MyAdModel ad;
  const RejectedOverviewTab({super.key, required this.ad});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Description Block
        Container(
          padding: EdgeInsets.all(16.sp),
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.description,
                style: AppTextStyles.title2.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.sp,
                ),
              ),
              SizedBox(height: 8.sp),
              Text(
                'Selling my personal MacBook Pro 16" with M3 Pro chip — purchased directly from Apple in December 2023. My daily driver for video editing and software development, performing flawlessly.',
                style: AppTextStyles.descriptions.copyWith(
                  color: AppColors.cardLightTextColor,
                  fontSize: 13.sp,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 8.sp),
              GestureDetector(
                onTap: () {},
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.l10n.readMore,
                      style: AppTextStyles.descriptions.copyWith(
                        color: AppColors.stepperTextColor,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 4.sp),
                    Icon(
                      Icons.chevron_right,
                      size: 16.sp,
                      color: AppColors.stepperTextColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.sp),

        ...[
          // Seller Profile
          Container(
            padding: EdgeInsets.all(16.sp),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Stack(
                  children: [
                    Container(
                      width: 44.sp,
                      height: 44.sp,
                      decoration: BoxDecoration(
                        color: AppColors.stepperTextColor, // #4C6FFF
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          'JM',
                          style: AppTextStyles.title2.copyWith(
                            color: AppColors.whiteColor,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 12.sp,
                        height: 12.sp,
                        decoration: BoxDecoration(
                          color: AppColors.liveColor, // #22C55E
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.whiteColor,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(width: 12.sp),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'James Mitchell',
                        style: AppTextStyles.title2.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.sp,
                          color: AppColors.titleTextColor,
                        ),
                      ),
                      SizedBox(height: 2.sp),
                      Text(
                        context.l10n.memberSinceDotListings(
                          DateFormat('MMM yyyy').format(DateTime(2022)),
                          47,
                        ),
                        style: AppTextStyles.descriptions.copyWith(
                          color: AppColors.cardLightTextColor,
                          fontSize: 11.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.sp),

          // Safety Tips
          Container(
            padding: EdgeInsets.all(16.sp),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 16.sp,
                      color: AppColors.titleTextColor,
                    ),
                    SizedBox(width: 6.sp),
                    Text(
                      context.l10n.safetyTipsTitle,
                      style: AppTextStyles.title2.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 12.sp,
                        letterSpacing: 0.5,
                        color: AppColors.titleTextColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.sp),
                SafetyTipItem(text: context.l10n.safetyTip1),
                SafetyTipItem(text: context.l10n.safetyTip2),
                SafetyTipItem(text: context.l10n.safetyTip3),
                SafetyTipItem(text: context.l10n.safetyTip4),
              ],
            ),
          ),
        ],
        SizedBox(height: 16.sp),
      ],
    );
  }
}

class SafetyTipItem extends StatelessWidget {
  final String text;
  const SafetyTipItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.sp),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: AppTextStyles.descriptions.copyWith(
              color: AppColors.titleTextColor,
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.descriptions.copyWith(
                color: AppColors.titleTextColor,
                fontSize: 12.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
