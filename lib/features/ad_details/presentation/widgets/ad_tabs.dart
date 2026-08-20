import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdTabs extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabChanged;

  const AdTabs({
    super.key,
    required this.selectedIndex,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // height: 35.sp,
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 10.sp),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          _buildTab(title: 'Overview', isActive: selectedIndex == 0, index: 0),
          SizedBox(width: 24.sp),
          _buildTab(title: 'Details', isActive: selectedIndex == 1, index: 1),
          // SizedBox(width: 24.sp),
          // _buildTab(title: 'Photos', isActive: selectedIndex == 2, index: 2),
        ],
      ),
    );
  }

  Widget _buildTab({
    required String title,
    required bool isActive,
    required int index,
  }) {
    return GestureDetector(
      onTap: () => onTabChanged(index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
              color: isActive ? AppColors.stepperTextColor : AppColors.TabColor,
            ),
          ),
          if (isActive) ...[
            SizedBox(height: 6.sp),
            Container(
              height: 2.sp,
              width: 45.sp,
              decoration: BoxDecoration(
                color: AppColors.stepperTextColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(99.r),
                  topRight: Radius.circular(99.r),
                ),
              ),
            ),
          ] else ...[
            SizedBox(
              height: 9.sp,
            ), // Placeholder for the indicator height to prevent shifting
          ],
        ],
      ),
    );
  }
}
