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


class OverviewTab extends StatelessWidget {
  final MyAdModel ad;
  final MyAdDetailResponseModel? detailResponse;
  const OverviewTab({super.key, required this.ad, this.detailResponse});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ad Overview',
            style: AppTextStyles.title2.copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 16.h),
          InfoRow(label: 'Ad Number', value: ad.adNumber),
          InfoRow(label: 'Category', value: ad.category),
          InfoRow(label: 'Location', value: ad.location),
          InfoRow(label: 'Date Posted', value: ad.date),
          InfoRow(
            label: 'Status',
            value: (detailResponse?.data?.status ?? ad.status).toUpperCase(),
          ),
          if (ad.badge != null)
            InfoRow(label: 'Badge', value: ad.badge!.toUpperCase()),
          SizedBox(height: 20.h),
          Text(
            'Description',
            style: AppTextStyles.title2.copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 8.h),
          Text(
            'This ad was posted to help sell the item quickly at a competitive price. '
            'The item is in great condition and ready for immediate purchase. '
            'Contact us for more details or to arrange a viewing.',
            style: AppTextStyles.descriptions.copyWith(
              color: AppColors.subtitleTextColor,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Text(
            label,
            style: AppTextStyles.descriptions.copyWith(
              color: AppColors.cardLightTextColor,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: AppTextStyles.descriptions2.copyWith(
              color: AppColors.titleTextColor,
            ),
          ),
        ],
      ),
    );
  }
}