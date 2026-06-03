import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/extraction_status_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AiExtractionCard extends StatelessWidget {
  final VoidCallback? onTap;

  const AiExtractionCard({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.blackColor.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: AppColors.colorWith10Opacity,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Image.asset(AppImages.ai, height: 36.h, width: 36.w),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI is extracting details',
                        style: AppTextStyles.labelText.copyWith(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'About 10 seconds remaining',
                        style: AppTextStyles.description1.copyWith(
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '50%',
                  style: AppTextStyles.buttonText2.copyWith(
                    fontSize: 14.sp,
                    color: AppColors.stepperTextColor,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            // Global Progress Bar
            LinearProgressIndicator(
              value: 0.5,
              backgroundColor: AppColors.ScrollColor,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColors.stepperTextColor,
              ),
              minHeight: 4.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 20.h),
            const Divider(color: AppColors.ScrollColor, height: 1),
            SizedBox(height: 16.h),
            // Status Items
            const ExtractionStatusItem(
              title: 'Title',
              status: ExtractionStatus.done,
            ),
            const ExtractionStatusItem(
              title: 'Category',
              status: ExtractionStatus.done,
            ),
            const ExtractionStatusItem(
              title: 'Condition',
              status: ExtractionStatus.working,
            ),
            const ExtractionStatusItem(
              title: 'Price',
              status: ExtractionStatus.working,
            ),
            const ExtractionStatusItem(
              title: 'Description',
              status: ExtractionStatus.working,
            ),
            const ExtractionStatusItem(
              title: 'Details',
              status: ExtractionStatus.working,
            ),
            const ExtractionStatusItem(
              title: 'Photos',
              status: ExtractionStatus.working,
            ),
          ],
        ),
      ),
    );
  }
}
