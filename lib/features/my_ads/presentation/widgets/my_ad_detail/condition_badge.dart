import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';

class ConditionBadge extends StatelessWidget {
  final String condition;
  const ConditionBadge({required this.condition});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.5.sp, vertical: 4.5.sp),
      decoration: BoxDecoration(
        color: AppColors.stepperTextColor,
        borderRadius: BorderRadius.circular(999.r),
      ),
      child: Text(
        condition.toUpperCase(),
        style: AppTextStyles.cardText1.copyWith(
          color: AppColors.whiteColor,
          fontSize: 8.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
