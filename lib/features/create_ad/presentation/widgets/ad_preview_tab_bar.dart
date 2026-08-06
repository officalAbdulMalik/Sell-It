import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdPreviewTabBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabChanged;

  const AdPreviewTabBar({
    super.key,
    required this.selectedIndex,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          _TabItem(
            title: 'Overview',
            index: 0,
            selectedIndex: selectedIndex,
            onTap: onTabChanged,
          ),
          SizedBox(width: 24.w),
          _TabItem(
            title: 'Details',
            index: 1,
            selectedIndex: selectedIndex,
            onTap: onTabChanged,
          ),
          // SizedBox(width: 24.w),
          // _TabItem(
          //   title: 'Photos',
          //   index: 2,
          //   selectedIndex: selectedIndex,
          //   onTap: onTabChanged,
          // ),
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  final String title;
  final int index;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _TabItem({
    required this.title,
    required this.index,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = selectedIndex == index;
    return GestureDetector(
      onTap: () => onTap(index),
      child: Column(
        children: [
          Text(
            title,
            style: AppTextStyles.buttonText2.copyWith(
              fontSize: 11.sp,
              color: isActive ? AppColors.stepperTextColor : AppColors.TabColor,
            ),
          ),
          SizedBox(height: 8.h),
          if (isActive)
            Container(
              height: 2.h,
              width: 50.w,
              color: AppColors.stepperTextColor,
            )
          else
            Container(height: 2.h),
        ],
      ),
    );
  }
}
