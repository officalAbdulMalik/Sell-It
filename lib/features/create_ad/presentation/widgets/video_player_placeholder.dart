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
      height: 200.sp,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        image: DecorationImage(image: AssetImage(imagePath), fit: BoxFit.cover),
      ),
      child: Stack(
        children: [
          // Play icon
          Center(
            child: Container(
              padding: EdgeInsets.all(12.sp),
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
            bottom: 12.sp,
            left: 12.sp,
            right: 12.sp,
            child: Row(
              children: [
                Icon(
                  Icons.play_arrow,
                  color: AppColors.whiteColor,
                  size: 16.sp,
                ),
                SizedBox(width: 4.sp),
                Icon(Icons.volume_up, color: AppColors.whiteColor, size: 16.sp),
                SizedBox(width: 8.sp),
                Text(
                  timeText,
                  style: AppTextStyles.cardText.copyWith(
                    color: AppColors.whiteColor,
                    fontSize: 10.sp,
                  ),
                ),
                SizedBox(width: 8.sp),
                Expanded(
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: AppColors.whiteColor.withValues(
                      alpha: 0.3,
                    ),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.whiteColor,
                    ),
                    minHeight: 2.sp,
                  ),
                ),
                SizedBox(width: 8.sp),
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
