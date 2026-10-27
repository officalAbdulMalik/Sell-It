import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class FeedError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const FeedError({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 40.sp),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 48.sp,
              color: AppColors.cardLightTextColor,
            ),
            SizedBox(height: 12.sp),
            Text(
              context.l10n.couldNotLoadFeed,
              style: AppTextStyles.title2.copyWith(
                color: AppColors.titleTextColor,
              ),
            ),
            SizedBox(height: 4.sp),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.descriptions.copyWith(
                color: AppColors.cardLightTextColor,
                fontSize: 12.sp,
              ),
            ),
            SizedBox(height: 16.sp),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.stepperTextColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                context.l10n.retry,
                style: AppTextStyles.descriptions2.copyWith(
                  color: AppColors.whiteColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
