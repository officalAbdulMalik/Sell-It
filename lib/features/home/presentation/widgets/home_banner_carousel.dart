import 'dart:async';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class HomeBannerCarousel extends StatefulWidget {
  const HomeBannerCarousel({super.key});

  @override
  State<HomeBannerCarousel> createState() => _HomeBannerCarouselState();
}

class _HomeBannerCarouselState extends State<HomeBannerCarousel> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _timer;
  final int _itemCount = 6;

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_pageController.hasClients) {
        int nextPage = (_currentPage + 1) % _itemCount;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    return Column(
      children: [
        SizedBox(
          height: isTablet ? 240.sp : 180.sp,
          width: double.infinity,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _itemCount,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: Container(
                  color: const Color(0xFF386BF6),
                  child: Stack(
                    children: [
                      // Banner Illustration pinned to right with sharp, non-distorted aspect ratio
                      Positioned(
                        right: 0,
                        top: 0,
                        bottom: 0,
                        child: Image.asset(
                          AppImages.banner,
                          fit: BoxFit.fitHeight,
                          alignment: Alignment.centerRight,
                          filterQuality: FilterQuality.high,
                        ),
                      ),
                      // Decorative soft glow
                      Positioned(
                        right: -20.sp,
                        top: isTablet ? 10.sp : 16.sp,
                        child: Container(
                          width: isTablet ? 180.sp : 140.sp,
                          height: isTablet ? 180.sp : 140.sp,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.05),
                          ),
                        ),
                      ),
                      // "Start now" badge button
                      Positioned(
                        left: isTablet ? 36.sp : 20.sp,
                        top: isTablet ? 36.sp : 26.sp,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 14.sp : 9.sp,
                            vertical: isTablet ? 6.sp : 4.sp,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.85),
                              width: 1.2,
                            ),
                          ),
                          child: Text(
                            context.l10n.startNow,
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: isTablet ? 12.sp : 10.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      // Main Headline text
                      Positioned(
                        left: isTablet ? 36.sp : 20.sp,
                        top: isTablet ? 82.sp : 62.sp,
                        child: Text(
                          context.l10n.advertiseYourCompanyOnSellIt,
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: isTablet ? 28.sp : 20.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            height: 1.22,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        SizedBox(height: 12.sp),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _itemCount,
            (index) => Container(
              width: isTablet ? 7.sp : 6.sp,
              height: isTablet ? 7.sp : 6.sp,
              margin: EdgeInsets.symmetric(horizontal: 3.sp),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _currentPage == index
                    ? AppColors.stepperTextColor
                    : const Color(0xFFD3D8E5),
              ),
            ),
          ),
        ),
        SizedBox(height: 16.sp),
      ],
    );
  }
}
