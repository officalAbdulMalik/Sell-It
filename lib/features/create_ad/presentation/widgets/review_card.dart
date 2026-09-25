import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';

/// Reusable card container used in the review details screen.
class ReviewCard extends StatelessWidget {
  final Widget child;

  const ReviewCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 12.sp),
      padding: EdgeInsets.only(
        top: 16,
        left: 16.sp,
        right: 16.sp,
        bottom: 5.sp,
      ),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: child,
    );
  }
}
