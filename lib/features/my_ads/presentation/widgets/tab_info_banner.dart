import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TabInfoBanner extends StatelessWidget {
  final String imagePath;
  final String message;
  final Color bgColor;
  final Color textColor;
  final Color? imageColor;

  const TabInfoBanner({
    super.key,
    required this.imagePath,
    required this.message,
    required this.bgColor,
    required this.textColor,
    this.imageColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 12.sp),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12.r),
        // border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            imagePath,
            height: 16.sp,
            width: 16.sp,
            color: imageColor,
          ),
          SizedBox(width: 8.sp),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodyMedium17.copyWith(
                color: textColor,
                fontSize: 12.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
