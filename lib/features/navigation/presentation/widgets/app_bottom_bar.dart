import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'bottom_bar_item.dart';
import 'notched_bottom_bar_painter.dart';
import 'package:cell_it/core/localization/app_locale.dart';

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

    TokenManager.instance.getToken();

    final double barHeight = isTablet ? 38.sp : 68.sp;
    final double sellButtonSize = isTablet ? 26.sp : 50.sp;
    final double extraTopSpace = isTablet ? 14.sp : 28.sp;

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
                  horizontal: isTablet ? 12.sp : 18.sp,
                  vertical: isTablet ? 2.sp : 4.sp,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          BottomBarItem(
                            label: context.l10n.home,
                            imagePath: AppImages.homeicon,
                            isActive: currentIndex == 0,
                            onTap: () => onItemSelected(0),
                          ),
                          BottomBarItem(
                            label: context.l10n.chat,
                            imagePath: AppImages.chatIcon,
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
                            label: context.l10n.myAds,
                            imagePath: AppImages.adsIcon,
                            activeImagePath: AppImages.selectmyads,
                            isActive: currentIndex == 3,
                            onTap: () => onItemSelected(3),
                            color: Colors.transparent,
                          ),
                          BottomBarItem(
                            label: context.l10n.account,
                            imagePath: AppImages.accountIcon,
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
            bottom: isTablet ? 20.sp : 50.sp,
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
          // ── "Sell" label — aligned horizontally with other tabs' labels ────
          Positioned(
            bottom: isTablet ? 8.sp : 17.sp,
            child: GestureDetector(
              onTap: onSellTap,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  context.l10n.sell,
                  maxLines: 1,
                  style: AppTextStyles.bodyMedium10.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: isTablet ? 4.5.sp : 10.sp,
                    color: AppColors.activeColor,
                    height: 1.1,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
