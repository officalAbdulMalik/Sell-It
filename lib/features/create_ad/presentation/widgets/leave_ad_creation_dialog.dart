import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'package:cell_it/features/create_ad/presentation/pages/ad_preview_screen.dart';

class LeaveAdCreationDialog extends StatelessWidget {
  final AnalyzeVideoResponseModel? data;
  final String? videoPath;

  const LeaveAdCreationDialog({super.key, this.data, this.videoPath});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Container(
        width: 327.w,
        padding: EdgeInsets.fromLTRB(10.w, 28.h, 10.w, 28.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Red Icon
            Center(
              child: Image.asset(AppImages.danger, height: 125.h, width: 125.w),
            ),
            SizedBox(height: 24.h),

            // Title
            Text(
              'Leave ad creation?',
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
            SizedBox(height: 8.h),

            // Subtitle
            Text(
              "You'll lose everything you've added to this\nad so far.",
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
            SizedBox(height: 32.h),

            // Yes Button
            SizedBox(
              width: double.infinity,
              height: 50.h,
              child: ElevatedButton(
                onPressed: () {
                  // Pop the dialog
                  Navigator.of(context).pop();
                  // Navigate to AdPreviewScreen
                  final safeData = data ?? AnalyzeVideoResponseModel.empty();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => AdPreviewScreen(
                        data: safeData,
                        videoPath: videoPath,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.stepperTextColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Yes',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.w600,
                    fontSize: 16.sp,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            SizedBox(height: 12.h),

            // No Button
            SizedBox(
              width: double.infinity,
              height: 50.h,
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
                  'No',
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
