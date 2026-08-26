import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cell_it/core/utils/responsive.dart';

class AdMediaCarousel extends StatelessWidget {
  final String imageUrl;

  const AdMediaCarousel({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    return Container(
      width: double.infinity,
      height: isTablet ? 140.sp : 240.sp,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(22.r),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl.isNotEmpty)
            CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              placeholder: (context, url) =>
                  Container(color: AppColors.bgColor),
              errorWidget: (context, url, error) => Container(
                color: AppColors.bgColor,
                child: const Icon(Icons.error),
              ),
            )
          else
            Container(color: AppColors.bgColor),
          // Play button overlay
          Center(
            child: Container(
              width: 56.sp,
              height: 56.sp,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.3),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.5),
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.play_arrow_rounded,
                color: AppColors.whiteColor,
                size: 32.sp,
              ),
            ),
          ),
          // Bottom controls overlay
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 12.sp),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.6),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Progress bar
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 4.sp,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(2.r),
                          ),
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: 0.15, // Approx 0:36 of 3:47
                            child: Container(
                              height: 4.sp,
                              decoration: BoxDecoration(
                                color: AppColors.stepperTextColor,
                                borderRadius: BorderRadius.circular(2.r),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.sp),
                  // Icons and Time
                  Row(
                    children: [
                      Icon(
                        Icons.play_arrow_rounded,
                        color: AppColors.whiteColor,
                        size: 16.sp,
                      ),
                      SizedBox(width: 8.sp),
                      Icon(
                        Icons.volume_up_rounded,
                        color: AppColors.whiteColor,
                        size: 14.sp,
                      ),
                      SizedBox(width: 8.sp),
                      Text(
                        '0:36 / 3:47',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 10.sp,
                          color: AppColors.whiteColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.fullscreen_rounded,
                        color: AppColors.whiteColor,
                        size: 16.sp,
                      ),
                    ],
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
