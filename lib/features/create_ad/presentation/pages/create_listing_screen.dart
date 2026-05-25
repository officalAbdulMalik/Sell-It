import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/create_ad/presentation/pages/analyzing_video_screen.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_step_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CreateListingScreen extends StatelessWidget {
  const CreateListingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: const CustomStepAppBar(
        title: 'CreateListing',
        currentStep: 1,
        totalSteps: 4,
      ),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 16.h),
            // Camera Viewfinder Placeholder
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.ScrollColor,
                    image: const DecorationImage(
                      image: AssetImage(AppImages.gradientCar),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Top Left Corner
                      Positioned(
                        top: 16.h,
                        left: 16.w,
                        child: _buildCorner(isTopLeft: true),
                      ),
                      // Top Right Corner
                      Positioned(
                        top: 16.h,
                        right: 16.w,
                        child: _buildCorner(isTopRight: true),
                      ),
                      // Bottom Left Corner
                      Positioned(
                        bottom: 16.h,
                        left: 16.w,
                        child: _buildCorner(isBottomLeft: true),
                      ),
                      // Bottom Right Corner
                      Positioned(
                        bottom: 16.h,
                        right: 16.w,
                        child: _buildCorner(isBottomRight: true),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 40.h),
            // Record Button
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AnalyzingVideoScreen(),
                  ),
                );
              },
              child: Container(
                width: 80.w,
                height: 80.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.redColor.withValues(alpha: 0.2),
                ),
                child: Center(
                  child: Container(
                    width: 60.w,
                    height: 60.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.redColor,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 30.h),
            // Choose from library Button
            TextButton.icon(
              onPressed: () {},
              icon: Icon(Icons.upload_outlined, color: AppColors.primaryColor, size: 20.sp),
              label: Text(
                'Choose from library',
                style: AppTextStyles.buttonText2.copyWith(
                  fontSize: 14.sp,
                  color: AppColors.primaryColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SizedBox(height: 30.h),
          ],
        ),
      ),
    );
  }

  Widget _buildCorner({
    bool isTopLeft = false,
    bool isTopRight = false,
    bool isBottomLeft = false,
    bool isBottomRight = false,
  }) {
    final double size = 30.w;
    final double thickness = 2.w;
    final Color color = AppColors.primaryColor;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          if (isTopLeft || isTopRight)
            Positioned(
              top: 0,
              left: isTopLeft ? 0 : null,
              right: isTopRight ? 0 : null,
              child: Container(width: size, height: thickness, color: color),
            ),
          if (isBottomLeft || isBottomRight)
            Positioned(
              bottom: 0,
              left: isBottomLeft ? 0 : null,
              right: isBottomRight ? 0 : null,
              child: Container(width: size, height: thickness, color: color),
            ),
          if (isTopLeft || isBottomLeft)
            Positioned(
              left: 0,
              top: isTopLeft ? 0 : null,
              bottom: isBottomLeft ? 0 : null,
              child: Container(width: thickness, height: size, color: color),
            ),
          if (isTopRight || isBottomRight)
            Positioned(
              right: 0,
              top: isTopRight ? 0 : null,
              bottom: isBottomRight ? 0 : null,
              child: Container(width: thickness, height: size, color: color),
            ),
        ],
      ),
    );
  }
}
