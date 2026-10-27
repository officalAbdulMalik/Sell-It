import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomTabletStepHeader extends StatelessWidget {
  final String title;
  final int currentStep;
  final int totalSteps;
  final VoidCallback? onBackPressed;

  const CustomTabletStepHeader({
    super.key,
    required this.title,
    required this.currentStep,
    this.totalSteps = 4,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 33.sp, vertical: 28.sp),
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 13.sp),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 8.sp),
            child: GestureDetector(
              onTap: onBackPressed ?? () => Navigator.pop(context),
              behavior: HitTestBehavior.opaque,
              child: Image.asset(
                AppImages.arrowleft,
                matchTextDirection: true,
                height: 30.sp,
                width: 30.sp,
              ),
            ),
          ),
          Text(
            title,
            style: AppTextStyles.profileTitle.copyWith(fontSize: 22.sp),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 6.sp),
            decoration: BoxDecoration(
              color: const Color(0xFFE0E7FF),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              '$currentStep / $totalSteps',
              style: TextStyle(
                color: AppColors.stepperTextColor,
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
