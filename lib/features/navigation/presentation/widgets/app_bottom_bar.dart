import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'bottom_bar_item.dart';
import 'notched_bottom_bar_painter.dart';

class AppBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onItemSelected;
  final VoidCallback onSellTap;

  const AppBottomBar({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
    required this.onSellTap,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    final double barHeight = isTablet ? 38.sp : 68.sp;
    final double sellButtonSize = isTablet ? 26.sp : 50.sp;
    final double extraTopSpace = isTablet ? 14.sp : 30.sp;

    return SizedBox(
      height: barHeight + extraTopSpace,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: extraTopSpace,
            bottom: 0,
            child: CustomPaint(
              painter: NotchedBottomBarPainter(
                cornerRadius: isTablet ? 10.r : 18.r,
                notchRadius: isTablet ? 16.r : 30.r,
                notchHeight: isTablet ? 14.r : 28.r,
                notchMargin: isTablet ? 5.r : 10.r,
                color: AppColors.whiteColor,
                shadowColor: Colors.transparent,
                shadowBlur: 0,
                shadowOffset: Offset.zero,
              ),
              child: Container(
                height: barHeight,
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 12.sp : 20.sp,
                  vertical: isTablet ? 2.sp : 8.sp,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          BottomBarItem(
                            label: 'Home',
                            ImagePath: AppImages.homeicon,
                            isActive: currentIndex == 0,
                            onTap: () => onItemSelected(0),
                          ),
                          BottomBarItem(
                            label: 'Chat',
                            ImagePath: AppImages.chatIcon,
                            isActive: currentIndex == 1,
                            onTap: () => onItemSelected(1),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: isTablet ? 44.sp : 88.sp),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          BottomBarItem(
                            label: 'My Ads',
                            ImagePath: AppImages.adsIcon,
                            activeImagePath: AppImages.selectmyads,
                            isActive: currentIndex == 3,
                            onTap: () => onItemSelected(3),
                            color: Colors.transparent,
                          ),
                          BottomBarItem(
                            label: 'Account',
                            ImagePath: AppImages.accountIcon,
                            isActive: currentIndex == 4,
                            onTap: () => onItemSelected(4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // ── Circle button — sits in the notch above the bar ──────────────
          Positioned(
            top: 0,
            child: GestureDetector(
              onTap: onSellTap,
              child: Container(
                width: sellButtonSize,
                height: sellButtonSize,
                decoration: BoxDecoration(
                  color: AppColors.stepperTextColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.add_rounded,
                  size: isTablet ? 14.sp : 26.sp,
                  color: AppColors.whiteColor,
                ),
              ),
            ),
          ),
          // ── "Sell" label — pinned to bar bottom, aligned with other labels ─
          Positioned(
            bottom: isTablet ? 4.sp : 10.sp,
            child: GestureDetector(
              onTap: onSellTap,
              child: Text(
                'Sell',
                style: AppTextStyles.bodyMedium10.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: isTablet ? 4.5.sp : null,
                  color: AppColors.activeColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
