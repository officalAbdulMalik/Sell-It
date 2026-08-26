import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cell_it/core/utils/responsive.dart';

class BottomBarItem extends StatelessWidget {
  final String label;
  final String imagePath;
  final String? activeImagePath;
  final bool isActive;
  final VoidCallback onTap;
  final Color? color;

  const BottomBarItem({
    super.key,
    required this.label,
    required this.imagePath,
    this.activeImagePath,
    required this.isActive,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    final Color activeColor = AppColors.stepperTextColor;
    final Color inactiveColor = isActive
        ? activeColor
        : (color == Colors.transparent
              ? AppColors.neutralColor700
              : (color ?? AppColors.neutralColor700));
    final Color? imageColor =
        (color == Colors.transparent || activeImagePath != null)
        ? null
        : (isActive ? activeColor : inactiveColor);
    final String currentImagePath = (isActive && activeImagePath != null)
        ? activeImagePath!
        : imagePath;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(isTablet ? 8.r : 18.r),
        child: Container(
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(vertical: isTablet ? 1.sp : 2.sp),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                currentImagePath,
                height: isTablet ? 12.sp : 20.sp,
                width: isTablet ? 12.sp : 20.sp,
                fit: BoxFit.contain,
                color: imageColor,
              ),
              SizedBox(height: isTablet ? 1.5.sp : 3.sp),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: AppTextStyles.bodyMedium10.copyWith(
                    color: inactiveColor,
                    fontSize: isTablet ? 4.5.sp : 10.sp,
                    height: 1.1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
