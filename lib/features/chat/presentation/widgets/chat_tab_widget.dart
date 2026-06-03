import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ChatTabWidget extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const ChatTabWidget({
    super.key,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: AppTextStyles.buttonText2.copyWith(
                  fontSize: 11.sp,
                  color: isSelected
                      ? AppColors.stepperTextColor
                      : AppColors.TabColor,
                ),
              ),
              SizedBox(height: 4.h),
              if (isSelected)
                Container(
                  height: 2.h,
                  width: 40.w, // Adjust width based on design
                  color: AppColors.stepperTextColor,
                ),
              if (!isSelected)
                SizedBox(height: 2.h), // Placeholder to maintain height
            ],
          ),
        ),
      ),
    );
  }
}
