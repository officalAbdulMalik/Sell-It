import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class MyAdsErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const MyAdsErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20.sp),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: AppColors.redColor, size: 48.sp),
            SizedBox(height: 16.sp),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium17.copyWith(
                color: AppColors.titleTextColor,
              ),
            ),
            SizedBox(height: 16.sp),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 24.sp,
                  vertical: 10.sp,
                ),
                decoration: BoxDecoration(
                  color: AppColors.stepperTextColor,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  context.l10n.retry,
                  style: AppTextStyles.buttonText.copyWith(
                    color: AppColors.whiteColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
