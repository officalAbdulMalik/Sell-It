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
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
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
            height: 174.h,
            decoration: BoxDecoration(
              color: AppColors.colorF1F1F3,
              borderRadius: BorderRadius.circular(14.r),
            ),
          ),
          SizedBox(height: 12.h),
          // Line 1 placeholder
          Container(
            width: 100.w,
            height: 14.h,
            decoration: BoxDecoration(
              color: AppColors.colorF1F1F3,
              borderRadius: BorderRadius.circular(6.r),
            ),
          ),
          SizedBox(height: 8.h),
          // Line 2 placeholder
          Container(
            width: double.infinity,
            height: 14.h,
            decoration: BoxDecoration(
              color: AppColors.colorF1F1F3,
              borderRadius: BorderRadius.circular(6.r),
            ),
          ),
          SizedBox(height: 6.h),
          // Line 3 placeholder
          Container(
            width: 70.w,
            height: 14.h,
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
