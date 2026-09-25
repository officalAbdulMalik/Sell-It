import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/widgets/bottom_sheets/map_action_bottom_sheet.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_state.dart';

class FeedAdInfoCard extends StatelessWidget {
  final FeedItemModel ad;
  final FeedAdSeller seller;

  const FeedAdInfoCard({
    super.key,
    required this.ad,
    required this.seller,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    final createdAtDate = DateTime.tryParse(ad.createdAt) ?? DateTime.now();
    final timeAgoText = DateFormat('dd MMM, yyyy').format(createdAtDate);

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: isTablet ? 16.sp : 13.sp,
        horizontal: isTablet ? 16.sp : 12.sp,
      ),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.whiteColor.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  ad.displayPrice,
                  style: AppTextStyles.title.copyWith(
                    fontSize: isTablet ? 24.sp : 29.sp,
                    color: AppColors.blackTextColor,
                  ),
                ),
              ),
              if (ad.aiAnalysis.detectedCondition.isNotEmpty)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isTablet ? 10.sp : 6.5.sp,
                    vertical: isTablet ? 5.sp : 4.5.sp,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.stepperTextColor,
                    borderRadius: BorderRadius.circular(999.r),
                  ),
                  child: Text(
                    ad.aiAnalysis.detectedCondition
                        .split(' ')
                        .first
                        .toUpperCase(),
                    style: AppTextStyles.cardText1.copyWith(
                      fontSize: isTablet ? 11.sp : 8.sp,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: isTablet ? 8.sp : 5.sp),
          Text(
            ad.displayTitle,
            style: AppTextStyles.title2.copyWith(
              fontSize: isTablet ? 16.sp : 12.sp,
            ),
          ),
          SizedBox(height: isTablet ? 8.sp : 5.sp),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    AppBottomSheet.show(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) =>
                          MapActionBottomSheet(location: ad.location),
                    );
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    children: [
                      Image.asset(
                        AppImages.locationIcon,
                        height: isTablet ? 16.sp : 15.sp,
                        width: isTablet ? 16.sp : 15.sp,
                      ),
                      SizedBox(width: isTablet ? 5.sp : 3.sp),
                      Flexible(
                        child: Text(
                          ad.location,
                          style: AppTextStyles.cardText.copyWith(
                            fontSize: isTablet ? 12.sp : 10.sp,
                            color: AppColors.cardLightTextColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 4.sp),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: isTablet ? 16.sp : 20.sp,
                        color: AppColors.stepperTextColor,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 8.sp),
              Text(
                timeAgoText,
                style: AppTextStyles.cardText.copyWith(
                  fontSize: isTablet ? 12.sp : 10.sp,
                  color: AppColors.cardLightTextColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
