import 'package:cell_it/configs/color/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

class MyAdsShimmerList extends StatelessWidget {
  const MyAdsShimmerList({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 4.sp),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (_, i) => const _MyAdCardShimmer(),
          childCount: 3, // Show 3 skeleton cards
        ),
      ),
    );
  }
}

class _MyAdCardShimmer extends StatelessWidget {
  const _MyAdCardShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.sp),
      padding: EdgeInsets.all(12.sp),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.blackColor.withOpacity(0.05)),
      ),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image placeholder
                Container(
                  width: 90.sp,
                  height: 90.sp,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                SizedBox(width: 12.sp),
                // Text lines placeholder
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 16.sp,
                        color: Colors.white,
                      ),
                      SizedBox(height: 8.sp),
                      Container(
                        width: 120.sp,
                        height: 14.sp,
                        color: Colors.white,
                      ),
                      SizedBox(height: 16.sp),
                      Container(width: 80.sp, height: 16.sp, color: Colors.white),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.sp),
            // Buttons row placeholder
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Container(
                    height: 40.sp,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ),
                SizedBox(width: 12.sp),
                Expanded(
                  child: Container(
                    height: 40.sp,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
