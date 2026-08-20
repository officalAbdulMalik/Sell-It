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
      if (!statusMatrix.containsKey(key)) return ExtractionStatus.skeleton;
      final val = statusMatrix[key];
      final valStr = val?.toString().toLowerCase();
      if (val == true || valStr == 'done' || valStr == 'completed') {
        return ExtractionStatus.done;
      }
      if (valStr == 'skeleton' || valStr == 'pending' || valStr == 'waiting') {
        return ExtractionStatus.skeleton;
      }
      return ExtractionStatus.working;
    }


    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(20.sp),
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
                  padding: EdgeInsets.all(10.sp),
                  decoration: BoxDecoration(
                    color: AppColors.colorWith10Opacity,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Image.asset(AppImages.ai, height: 36.sp, width: 36.sp),
                ),
                SizedBox(width: 10.sp),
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
                      SizedBox(height: 4.sp),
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
            SizedBox(height: 16.sp),
            // Global Progress Bar
            LinearProgressIndicator(
              value: percent / 100.0,
              backgroundColor: AppColors.ScrollColor,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColors.stepperTextColor,
              ),
              minHeight: 4.sp,
              borderRadius: BorderRadius.circular(4.r),
            ),
            SizedBox(height: 20.sp),
            const Divider(color: AppColors.ScrollColor, height: 1),
            SizedBox(height: 16.sp),
            // Status Items
            ExtractionStatusItem(
              title: 'Title',
              status: getStatus('title'),
            ),
            ExtractionStatusItem(
              title: 'Category',
              status: getStatus('category'),
            ),
            ExtractionStatusItem(
              title: 'Condition',
              status: getStatus('condition'),
            ),
            ExtractionStatusItem(
              title: 'Price',
              status: getStatus('price'),
            ),
            ExtractionStatusItem(
              title: 'Description',
              status: getStatus('description'),
            ),
            ExtractionStatusItem(
              title: 'Details',
              status: getStatus('details'),
            ),
            ExtractionStatusItem(
              title: 'Photos',
              status: getStatus('photos'),
            ),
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
