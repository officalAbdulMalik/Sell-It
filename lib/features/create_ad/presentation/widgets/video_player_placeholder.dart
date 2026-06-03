import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class VideoPlayerPlaceholder extends StatelessWidget {
  final String imagePath;
  final double progress;
  final String timeText;

  const VideoPlayerPlaceholder({
    super.key,
    required this.imagePath,
    this.progress = 0.15,
    this.timeText = '0:36 / 3:47',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 200.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        image: DecorationImage(image: AssetImage(imagePath), fit: BoxFit.cover),
      ),
      child: Stack(
        children: [
          // Play icon
          Center(
            child: Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.blackColor.withValues(alpha: 0.4),
              ),
              child: Icon(
                Icons.play_arrow,
                color: AppColors.whiteColor,
                size: 30.sp,
              ),
            ),
          ),
          // Progress bar and time
          Positioned(
            bottom: 12.h,
            left: 12.w,
            right: 12.w,
            child: Row(
              children: [
                Icon(
                  Icons.play_arrow,
                  color: AppColors.whiteColor,
                  size: 16.sp,
                ),
                SizedBox(width: 4.w),
                Icon(Icons.volume_up, color: AppColors.whiteColor, size: 16.sp),
                SizedBox(width: 8.w),
                Text(
                  timeText,
                  style: AppTextStyles.cardText.copyWith(
                    color: AppColors.whiteColor,
                    fontSize: 10.sp,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: AppColors.whiteColor.withValues(
                      alpha: 0.3,
                    ),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.whiteColor,
                    ),
                    minHeight: 2.h,
                  ),
                ),
                SizedBox(width: 8.w),
                Icon(
                  Icons.fullscreen,
                  color: AppColors.whiteColor,
                  size: 16.sp,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
