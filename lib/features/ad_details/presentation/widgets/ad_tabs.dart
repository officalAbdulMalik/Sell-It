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
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          _buildTab(title: 'Overview', isActive: selectedIndex == 0, index: 0),
          SizedBox(width: 24.w),
          _buildTab(title: 'Details', isActive: selectedIndex == 1, index: 1),
          SizedBox(width: 24.w),
          _buildTab(title: 'Photos', isActive: selectedIndex == 2, index: 2),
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
              fontSize: 14.sp,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
              color: isActive
                  ? const Color(0xFF6366F1)
                  : const Color(0xFF64748B),
            ),
          ),
          if (isActive) ...[
            SizedBox(height: 6.h),
            Container(
              height: 3.h,
              width: 32.w,
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ] else ...[
            SizedBox(
              height: 9.h,
            ), // Placeholder for the indicator height to prevent shifting
          ],
        ],
      ),
    );
  }
}
