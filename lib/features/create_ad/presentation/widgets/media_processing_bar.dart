import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';

/// Progress bar indicator shown during local media preparation or server upload.
class MediaProcessingBar extends StatelessWidget {
  final String label;
  final int? percent;

  const MediaProcessingBar({
    super.key,
    required this.label,
    this.percent,
  });

  @override
  Widget build(BuildContext context) {
    final text = percent != null && percent! > 0
        ? '$label… $percent%'
        : '$label…';

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 8.sp),
      padding: EdgeInsets.symmetric(horizontal: 14.sp, vertical: 10.sp),
      decoration: BoxDecoration(
        color: AppColors.bgColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 16.sp,
            height: 16.sp,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.stepperTextColor,
            ),
          ),
          SizedBox(width: 10.sp),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.descriptions2.copyWith(
                color: AppColors.textColor7D828F,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
