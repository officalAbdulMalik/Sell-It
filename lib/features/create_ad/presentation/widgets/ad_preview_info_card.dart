import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdPreviewInfoCard extends StatelessWidget {
  final AnalyzeVideoResponseModel data;

  const AdPreviewInfoCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Rs ${data.estimatedMarketPrice}',
                style: AppTextStyles.title.copyWith(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.stepperTextColor,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  data.detectedCondition.isNotEmpty
                      ? data.detectedCondition.toUpperCase()
                      : 'UNKNOWN',
                  style: AppTextStyles.buttonText2.copyWith(
                    color: AppColors.whiteColor,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            data.suggestedTitle.isNotEmpty ? data.suggestedTitle : 'No Title',
            style: AppTextStyles.title.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12.h),
        ],
      ),
    );
  }
}
