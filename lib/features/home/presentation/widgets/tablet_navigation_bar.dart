import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
          label: 'Home',
          imagePath: AppImages.homeicon,
          isActive: activeIndex == 0,
          onTap: onHomeTap,
        ),
        const SizedBox(width: 16),
        // Chat
        _buildNavItem(
          label: 'Chat',
          imagePath: AppImages.chatIcon,
          isActive: activeIndex == 1,
          onTap: onChatTap,
        ),
        const SizedBox(width: 16),
        // My Ads
        _buildNavItem(
          label: 'My Ads',
          imagePath: AppImages.adsIcon,
          activeImagePath: AppImages.selectmyads,
          color: Colors.transparent,
          isActive:
              activeIndex ==
              3, // Assuming 3 for My Ads based on persistent nav index
          onTap: onMyAdsTap,
        ),
        const Spacer(),
        // + Sell Button
        GestureDetector(
          onTap: onSellTap,
          child: Container(
            width: 99,
            height: 37,
            decoration: BoxDecoration(
              color: AppColors.primaryColor, // the blue button color
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add, color: AppColors.whiteColor, size: 18),
                const SizedBox(width: 4),
                Text(
                  'Sell',
                  style: AppTextStyles.bodyMedium10.copyWith(
                    color: AppColors.whiteColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 14.sp,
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.colorWith10Opacity : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              currentImagePath,
              height: 20,
              width: 20,
              color: imageColor,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTextStyles.bodyMedium10.copyWith(
                color: isActive ? activeColor : inactiveColor,
                fontWeight: FontWeight.w600,
                fontSize: 14.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
