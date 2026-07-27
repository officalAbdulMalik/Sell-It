import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BottomBarItem extends StatelessWidget {
  final String label;
  final String ImagePath;
  final String? activeImagePath;
  final bool isActive;
  final VoidCallback onTap;
  final Color? color;

  const BottomBarItem({
    super.key,
    required this.label,
    required this.ImagePath,
    this.activeImagePath,
    required this.isActive,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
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
        : ImagePath;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                currentImagePath,
                height: 20,
                width: 20,
                fit: BoxFit.contain,
                color: imageColor,
              ),
              SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium10.copyWith(
                  color: inactiveColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
