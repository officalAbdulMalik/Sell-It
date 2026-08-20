import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NavigationPlaceholder extends StatelessWidget {
  final String title;
  final String subtitle;

  const NavigationPlaceholder({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24.sp, 24.sp, 24.sp, 140.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.bodyMedium10),
          SizedBox(height: 8.sp),
          Text(subtitle, style: AppTextStyles.description),
          SizedBox(height: 28.sp),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.whiteColor.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(28.r),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
