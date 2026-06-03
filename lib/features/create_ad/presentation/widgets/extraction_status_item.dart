import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum ExtractionStatus { done, working, skeleton }

class ExtractionStatusItem extends StatelessWidget {
  final String title;
  final ExtractionStatus status;

  const ExtractionStatusItem({
    super.key,
    required this.title,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        children: [
          _buildLeadingIcon(),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.labelText.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: status == ExtractionStatus.skeleton
                    ? AppColors.TextFieldHintColor
                    : AppColors.titleTextColor,
              ),
            ),
          ),
          _buildTrailingBadge(),
        ],
      ),
    );
  }

  Widget _buildLeadingIcon() {
    switch (status) {
      case ExtractionStatus.done:
        return Container(
          padding: EdgeInsets.all(4.w),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFE6F4EA), // Light green
          ),
          child: Icon(
            Icons.check,
            color: const Color(0xFF137333),
            size: 12.sp,
          ), // Green check
        );
      case ExtractionStatus.working:
        return Container(
          padding: EdgeInsets.all(4.w),
          child: SizedBox(
            width: 12.sp,
            height: 12.sp,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColors.stepperTextColor,
              ),
            ),
          ),
        );
      case ExtractionStatus.skeleton:
        return Container(
          width: 20.w,
          height: 20.w,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.ScrollColor, // Light grey for skeleton
          ),
        );
    }
  }

  Widget _buildTrailingBadge() {
    switch (status) {
      case ExtractionStatus.done:
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: const Color(0xFFE6F4EA), // Light green
            borderRadius: BorderRadius.circular(4.r),
          ),
          child: Text(
            'Done',
            style: AppTextStyles.buttonText2.copyWith(
              fontSize: 10.sp,
              color: const Color(0xFF137333),
            ),
          ),
        );
      case ExtractionStatus.working:
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: AppColors.stepperTextColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(4.r),
          ),
          child: Text(
            'Working',
            style: AppTextStyles.buttonText2.copyWith(
              fontSize: 10.sp,
              color: AppColors.stepperTextColor,
            ),
          ),
        );
      case ExtractionStatus.skeleton:
        return Container(
          width: 40.w,
          height: 20.h,
          decoration: BoxDecoration(
            color: AppColors.ScrollColor,
            borderRadius: BorderRadius.circular(4.r),
          ),
        );
    }
  }
}
