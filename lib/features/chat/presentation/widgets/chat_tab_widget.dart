import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cell_it/core/utils/responsive.dart';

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
    final isTablet = Responsive.isTablet(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: isTablet ? 16.sp : 12.sp),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: AppTextStyles.buttonText2.copyWith(
                fontSize: isTablet ? 13.sp : 11.sp,
                color: isSelected
                    ? AppColors.stepperTextColor
                    : AppColors.TabColor,
              ),
            ),
            SizedBox(height: 4.sp),
            if (isSelected)
              Container(
                height: 2.5.sp,
                width: isTablet ? 45.sp : 40.sp,
                color: AppColors.stepperTextColor,
              ),
            if (!isSelected)
              SizedBox(height: 2.5.sp),
          ],
        ),
      ),
    );
  }
}
