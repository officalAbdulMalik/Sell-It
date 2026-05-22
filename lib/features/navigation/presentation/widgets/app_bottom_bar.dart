import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../configs/app_images/app_images.dart';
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

  static const double _barHeight = 68;
  static const double _sellButtonSize = 50;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: (_barHeight + 32).h,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: CustomPaint(
              painter: NotchedBottomBarPainter(
                cornerRadius: 18.r,
                notchRadius: 30.w,
                notchHeight: 28.h,
                notchMargin: 10.w,
                color: AppColors.whiteColor,
                shadowColor: const Color(0x12000000),
                shadowBlur: 24,
                shadowOffset: const Offset(0, -6),
              ),
              child: Container(
                height: _barHeight.h,
                padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 8.h),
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
                    SizedBox(width: 88.w),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          BottomBarItem(
                            label: 'My Ads',
                            ImagePath: AppImages.adsIcon,
                            isActive: currentIndex == 3,
                            onTap: () => onItemSelected(3),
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
          Positioned(
            top: 7.h,
            child: GestureDetector(
              onTap: onSellTap,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: _sellButtonSize.w,
                    height: _sellButtonSize.w,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x26007BFF),
                          blurRadius: 12,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      size: 26.sp,
                      color: AppColors.whiteColor,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Sell',
                    style: AppTextStyles.buttonText.copyWith(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF444444),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
