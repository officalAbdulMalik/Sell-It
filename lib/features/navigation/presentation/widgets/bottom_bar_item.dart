import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BottomBarItem extends StatelessWidget {
  final String label;
  final String ImagePath;
  final bool isActive;
  final VoidCallback onTap;

  const BottomBarItem({
    super.key,
    required this.label,
    required this.ImagePath,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color activeColor = const Color(0xFF4A6CFF);
    final Color inactiveColor = const Color(0xFF7B7B7B);

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                ImagePath,
                height: 15.h,
                width: 15.w,
                fit: BoxFit.contain,
                color: isActive ? activeColor : inactiveColor,
              ),
              SizedBox(height: 4.h),
              Text(
                label,
                textAlign: TextAlign.center,
                style: AppTextStyles.buttonText.copyWith(
                  fontSize: 10.5.sp,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  color: isActive ? activeColor : inactiveColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
