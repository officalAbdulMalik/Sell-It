import 'dart:async';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/responsive.dart';

class HomeBannerCarousel extends StatefulWidget {
  const HomeBannerCarousel({super.key});

  @override
  State<HomeBannerCarousel> createState() => _HomeBannerCarouselState();
}

class _HomeBannerCarouselState extends State<HomeBannerCarousel> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _timer;
  final int _itemCount = 3;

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
          height: isTablet ? 160.sp : 189.sp,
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
              return Stack(
                children: [
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    top: 0,
                    child: const _BannerSellerIllustration(),
                  ),
                  Positioned(
                    right: -22.sp,
                    top: isTablet ? 10.sp : 16.sp,
                    child: Container(
                      width: isTablet ? 120.sp : 154.sp,
                      height: isTablet ? 120.sp : 154.sp,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.whiteColor.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                  Positioned(
                    left: isTablet ? 16.sp : 22.sp,
                    top: isTablet ? 24.sp : 50.sp,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 10.sp : 8.sp,
                        vertical: isTablet ? 5.sp : 4.sp,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: AppColors.whiteColor.withValues(alpha: 0.85),
                        ),
                      ),
                      child: Text(
                        'Start now',
                        style: AppTextStyles.buttonText.copyWith(
                          fontSize: isTablet ? 9.sp : 10.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.whiteColor,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: isTablet ? 16.sp : 22.sp,
                    top: isTablet ? 54.sp : 75.sp,
                    child: Text(
                      'Advertise Your\nCompany On Sell It',
                      style: AppTextStyles.title1.copyWith(
                        fontSize: isTablet ? 18.sp : 24.sp,
                        color: AppColors.whiteColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        SizedBox(height: 10.sp),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _itemCount,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: _currentPage == index
                  ? (isTablet ? 12.sp : 14.sp)
                  : (isTablet ? 6.sp : 8.sp),
              height: isTablet ? 6.sp : 8.sp,
              margin: EdgeInsets.symmetric(horizontal: 3.sp),
              decoration: BoxDecoration(
                color: _currentPage == index
                    ? AppColors.stepperTextColor
                    : const Color(0xFFD3D8E5),
                borderRadius: BorderRadius.circular(20.r),
              ),
            ),
          ),
        ),
        SizedBox(height: 16.sp),
      ],
    );
  }
}

class _BannerSellerIllustration extends StatelessWidget {
  const _BannerSellerIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: Image.asset(
          AppImages.banner,
          fit: BoxFit.fill,
          height: 175,
          width: double.infinity,
        ),
      ),
    );
  }
}
