import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/extraction_status_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AiExtractionCard extends StatelessWidget {
  final int percent;
  final String currentStep;
  final Map<String, dynamic> statusMatrix;
  final VoidCallback? onTap;

  const AiExtractionCard({
    super.key,
    this.percent = 0,
    this.currentStep = 'Preparing...',
    this.statusMatrix = const {},
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Helper to determine status from matrix
    ExtractionStatus getStatus(String key) {
      if (!statusMatrix.containsKey(key)) return ExtractionStatus.working;
      final val = statusMatrix[key];
      if (val == true || val == 'done') return ExtractionStatus.done;
      return ExtractionStatus.working;
    }

    // Default static layout if matrix is empty
    final bool useStatic = statusMatrix.isEmpty;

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
                        currentStep,
                        style: AppTextStyles.labelText.copyWith(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Extracting details...',
                        style: AppTextStyles.description1.copyWith(
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '$percent%',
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
              value: percent / 100.0,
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
            if (useStatic) ...[
              const ExtractionStatusItem(
                title: 'Title',
                status: ExtractionStatus.working,
              ),
              const ExtractionStatusItem(
                title: 'Category',
                status: ExtractionStatus.working,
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
            ] else ...[
              for (final key in statusMatrix.keys)
                ExtractionStatusItem(
                  title: _capitalize(key),
                  status: getStatus(key),
                ),
            ],
          ],
        ),
      ),
    );
  }

  String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() +
        text.substring(1).replaceAll(RegExp(r'([A-Z])'), r' $1');
  }
}
