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


class DetailsTab extends StatelessWidget {
  final MyAdModel ad;
  final MyAdDetailResponseModel? detailResponse;
  const DetailsTab({super.key, required this.ad, this.detailResponse});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Listing Details',
            style: AppTextStyles.title2.copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 16.h),
          DetailChip(label: 'Condition', value: 'Used'),
          SizedBox(height: 10.h),
          DetailChip(label: 'Price', value: ad.price),
          SizedBox(height: 10.h),
          DetailChip(label: 'Category', value: ad.category),
          SizedBox(height: 10.h),
          DetailChip(label: 'Ad Number', value: ad.adNumber),
          SizedBox(height: 10.h),
          DetailChip(label: 'Location', value: ad.location),
          SizedBox(height: 24.h),
          Text(
            'Seller Actions',
            style: AppTextStyles.title2.copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 14.h),
          Row(
            children: [
              Expanded(
                child: DetailActionButton(
                  icon: Icons.edit_outlined,
                  label: 'Edit Ad',
                  color: AppColors.stepperTextColor,
                  isOutlined: true,
                  onTap: () {},
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: DetailActionButton(
                  icon: Icons.rocket_launch_outlined,
                  label: 'Promote',
                  color: AppColors.stepperTextColor,
                  isOutlined: false,
                  onTap: () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DetailChip extends StatelessWidget {
  final String label;
  final String value;
  const DetailChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.borderOutlineColor),
      ),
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

class DetailActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isOutlined;
  final VoidCallback onTap;
  const DetailActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.isOutlined,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44.h,
        decoration: BoxDecoration(
          color: isOutlined
              ? AppColors.whiteColor
              : color.withValues(alpha: 0.10),
          border: isOutlined
              ? Border.all(color: AppColors.TextFieldHintColor)
              : null,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16.sp, color: color),
            SizedBox(width: 6.w),
            Text(
              label,
              style: AppTextStyles.descriptions2.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}