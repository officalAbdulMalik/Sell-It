import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class TabletNavigationBar extends StatelessWidget {
  final VoidCallback onHomeTap;
  final VoidCallback onChatTap;
  final VoidCallback onMyAdsTap;
  final VoidCallback onSellTap;
  final int activeIndex;

  const TabletNavigationBar({
    super.key,
    required this.onHomeTap,
    required this.onChatTap,
    required this.onMyAdsTap,
    required this.onSellTap,
    this.activeIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Home
        _buildNavItem(
          label: context.l10n.home,
          imagePath: AppImages.homeicon,
          isActive: activeIndex == 0,
          onTap: onHomeTap,
        ),
        SizedBox(width: 12.sp),
        // Chat
        _buildNavItem(
          label: context.l10n.chat,
          imagePath: AppImages.chatIcon,
          isActive: activeIndex == 1,
          onTap: onChatTap,
        ),
        SizedBox(width: 12.sp),
        // My Ads
        _buildNavItem(
          label: context.l10n.myAds,
          imagePath: AppImages.adsIcon,
          activeImagePath: AppImages.selectmyads,
          color: Colors.transparent,
          isActive: activeIndex == 2 || activeIndex == 3,
          onTap: onMyAdsTap,
        ),
        const Spacer(),
        // + Sell Button
        GestureDetector(
          onTap: onSellTap,
          child: Container(
            width: 105.sp,
            height: 42.sp,
            decoration: BoxDecoration(
              color: AppColors.primaryColor, // the blue button color
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add, color: AppColors.whiteColor, size: 16.sp),
                SizedBox(width: 4.sp),
                Text(
                  context.l10n.sell,
                  style: AppTextStyles.bodyMedium10.copyWith(
                    color: AppColors.whiteColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.sp,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavItem({
    required String label,
    required String imagePath,
    String? activeImagePath,
    required bool isActive,
    required VoidCallback onTap,
    Color? color,
  }) {
    final Color activeColor = AppColors.stepperTextColor; // primary blue
    final Color inactiveColor = AppColors.neutralColor700; // grey

    final Color? imageColor =
        (color == Colors.transparent || activeImagePath != null)
        ? null
        : (isActive ? activeColor : inactiveColor);
    final String currentImagePath = (isActive && activeImagePath != null)
        ? activeImagePath
        : imagePath;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 10.sp),
        decoration: BoxDecoration(
          color: isActive ? AppColors.colorWith10Opacity : Colors.transparent,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              currentImagePath,
              height: 20.sp,
              width: 20.sp,
              color: imageColor,
            ),
            SizedBox(width: 8.sp),
            Text(
              label,
              style: AppTextStyles.bodyMedium10.copyWith(
                color: isActive ? activeColor : inactiveColor,
                fontWeight: FontWeight.w600,
                fontSize: 13.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
