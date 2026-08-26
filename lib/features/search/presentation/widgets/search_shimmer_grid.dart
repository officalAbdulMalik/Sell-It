import 'package:cell_it/configs/color/colors.dart';
import 'package:flutter/material.dart';
import 'package:cell_it/configs/styles/app_layout.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

class SearchShimmerGrid extends StatelessWidget {
  const SearchShimmerGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 8.sp),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.sp,
        mainAxisSpacing: 12.sp,
        childAspectRatio: AppLayout.adGridAspectRatio,
      ),
      itemCount: 6,
      itemBuilder: (context, index) => const SearchCardShimmer(),
    );
  }
}

class SearchCardShimmer extends StatelessWidget {
  const SearchCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.colorF1F1F3,
      highlightColor: AppColors.whiteColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top image placeholder (174px x 174px, 14px radius)
          Container(
            width: double.infinity,
            height: 174.sp,
            decoration: BoxDecoration(
              color: AppColors.colorF1F1F3,
              borderRadius: BorderRadius.circular(14.r),
            ),
          ),
          SizedBox(height: 12.sp),
          // Line 1 placeholder
          Container(
            width: 100.sp,
            height: 14.sp,
            decoration: BoxDecoration(
              color: AppColors.colorF1F1F3,
              borderRadius: BorderRadius.circular(6.r),
            ),
          ),
          SizedBox(height: 8.sp),
          // Line 2 placeholder
          Container(
            width: double.infinity,
            height: 14.sp,
            decoration: BoxDecoration(
              color: AppColors.colorF1F1F3,
              borderRadius: BorderRadius.circular(6.r),
            ),
          ),
          SizedBox(height: 6.sp),
          // Line 3 placeholder
          Container(
            width: 70.sp,
            height: 14.sp,
            decoration: BoxDecoration(
              color: AppColors.colorF1F1F3,
              borderRadius: BorderRadius.circular(6.r),
            ),
          ),
        ],
      ),
    );
  }
}
