import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class LeaveAdCreationDialog extends StatelessWidget {
  const LeaveAdCreationDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Container(
        width: 327.sp,
        padding: EdgeInsets.fromLTRB(10.sp, 28.sp, 10.sp, 28.sp),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Red Icon
            Center(
              child: Image.asset(
                AppImages.danger,
                height: 125.sp,
                width: 125.sp,
              ),
            ),
            SizedBox(height: 24.sp),

            // Title
            Text(
              context.l10n.leaveAdCreation,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.w700,
                fontSize: 24.sp,
                height: 32 / 24,
                letterSpacing: 0.5,
                color: const Color(0xFF343A40),
              ),
            ),
            SizedBox(height: 8.sp),

            // Subtitle
            Text(
              context.l10n.loseEverythingAddedBreak,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.w500,
                fontSize: 12.sp,
                height: 22 / 12,
                letterSpacing: 0.5,
                color: const Color(0xFF6C6C6C),
              ),
            ),
            SizedBox(height: 32.sp),

            // Yes Button
            SizedBox(
              width: double.infinity,
              height: 50.sp,
              child: ElevatedButton(
                onPressed: () {
                  // Pop the dialog
                  Navigator.of(context).pop();
                  // Pop the current screen to go back
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.stepperTextColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  context.l10n.yes,
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.w600,
                    fontSize: 16.sp,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            SizedBox(height: 12.sp),

            // No Button
            SizedBox(
              width: double.infinity,
              height: 50.sp,
              child: TextButton(
                onPressed: () {
                  // Pop the dialog only
                  Navigator.of(context).pop();
                },
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.stepperTextColor.withValues(
                    alpha: 0.15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  context.l10n.noBtn,
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.w600,
                    fontSize: 16.sp,
                    color: AppColors.stepperTextColor,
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
