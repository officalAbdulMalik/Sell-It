import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/utils/price_formatter.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/condition_badge.dart';

class MyAdInfoCard extends StatelessWidget {
  final MyAdModel ad;
  final MyAdDetailResponseModel? detailResponse;
  final bool isTablet;

  const MyAdInfoCard({
    super.key,
    required this.ad,
    this.detailResponse,
    this.isTablet = false,
  });

  @override
  Widget build(BuildContext context) {
    final ai = detailResponse?.data?.aiAnalysis;
    final displayedTitle = (ai != null && ai.suggestedTitle.trim().isNotEmpty)
        ? ai.suggestedTitle.trim()
        : ad.title;

    final displayedPrice = (ai != null && ai.estimatedMarketPrice > 0)
        ? formatPrice(ai.estimatedMarketPrice)
        : ad.price;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.whiteColor.withValues(alpha: 0.7)),
      ),
      padding: EdgeInsets.all(16.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  displayedPrice,
                  style: AppTextStyles.title.copyWith(
                    fontSize: isTablet ? 20.sp : 24.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.titleTextColor,
                  ),
                ),
              ),
              ConditionBadge(
                condition: detailResponse?.data?.status ?? ad.status,
              ),
            ],
          ),
          SizedBox(height: 4.sp),
          Text(
            displayedTitle,
            style: AppTextStyles.title2.copyWith(
              color: AppColors.titleTextColor,
              fontWeight: FontWeight.w600,
              fontSize: isTablet ? 15.sp : 14.sp,
            ),
          ),
          SizedBox(height: isTablet ? 8.sp : 10.sp),
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: isTablet ? 16.sp : 14.sp,
                color: AppColors.stepperTextColor,
              ),
              SizedBox(width: 4.sp),
              Text(
                '${ad.location}  ',
                style: AppTextStyles.descriptions.copyWith(
                  color: AppColors.cardLightTextColor,
                  fontSize: isTablet ? 13.sp : 12.sp,
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: isTablet ? 16.sp : 14.sp,
                color: AppColors.stepperTextColor,
              ),
              const Spacer(),
              Text(
                ad.date,
                style: AppTextStyles.descriptions.copyWith(
                  color: AppColors.cardLightTextColor,
                  fontSize: isTablet ? 13.sp : 12.sp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
