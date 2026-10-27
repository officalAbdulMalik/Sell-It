import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/localization/app_locale.dart';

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
    final isTablet = Responsive.isTablet(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 16.sp : 12.sp,
        vertical: isTablet ? 12.sp : 10.sp,
      ),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          _buildTab(
            title: context.l10n.overview,
            isActive: selectedIndex == 0,
            index: 0,
            isTablet: isTablet,
          ),
          SizedBox(width: isTablet ? 32.sp : 24.sp),
          _buildTab(
            title: context.l10n.details,
            isActive: selectedIndex == 1,
            index: 1,
            isTablet: isTablet,
          ),
        ],
      ),
    );
  }

  Widget _buildTab({
    required String title,
    required bool isActive,
    required int index,
    required bool isTablet,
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
              fontSize: isTablet ? 14.sp : 11.sp,
              fontWeight: FontWeight.w700,
              color: isActive ? AppColors.stepperTextColor : AppColors.TabColor,
            ),
          ),
          if (isActive) ...[
            SizedBox(height: 6.sp),
            Container(
              height: 3.sp,
              width: isTablet ? 60.sp : 45.sp,
              decoration: BoxDecoration(
                color: AppColors.stepperTextColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(99.r),
                  topRight: Radius.circular(99.r),
                ),
              ),
            ),
          ] else ...[
            SizedBox(height: 9.sp),
          ],
        ],
      ),
    );
  }
}
