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


class PhotosTab extends StatelessWidget {
  final MyAdModel ad;
  final MyAdDetailResponseModel? detailResponse;
  const PhotosTab({super.key, required this.ad, this.detailResponse});

  // Extra sample images for the grid
  static const List<String> _sampleImages = [
    'https://images.unsplash.com/photo-1621007947382-bb3c3994e3fb?w=400&q=80',
    'https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=400&q=80',
    'https://images.unsplash.com/photo-1592750475338-74b7b21085ab?w=400&q=80',
    'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=400&q=80',
    'https://images.unsplash.com/photo-1606152421802-db97b9c7a11b?w=400&q=80',
    'https://images.unsplash.com/photo-1610945265064-0e34e5519bbf?w=400&q=80',
  ];

  @override
  Widget build(BuildContext context) {
    List<String> images = _sampleImages;
    String? videoUrl;
    if (detailResponse?.data != null) {
      if (detailResponse!.data!.extractedImages.isNotEmpty) {
        images = detailResponse!.data!.extractedImages;
      }
      videoUrl = detailResponse!.data!.videoUrl;
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Photos',
                style: AppTextStyles.title2.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: AppColors.stepperTextColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  '${images.length}',
                  style: AppTextStyles.cardText.copyWith(
                    color: AppColors.stepperTextColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: images.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8.w,
              mainAxisSpacing: 8.h,
              childAspectRatio: 1.0,
            ),
            itemBuilder: (_, i) => ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: Image.network(
                images[i],
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: AppColors.borderOutlineColor,
                  child: Icon(
                    Icons.image_outlined,
                    color: AppColors.cardLightTextColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}