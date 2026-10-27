import 'package:cell_it/configs/color/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class FeedSkeleton extends StatelessWidget {
  const FeedSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SkeletonSection(label: context.l10n.recentlyViewed),
        SizedBox(height: 20.sp),
        _SkeletonSection(label: context.l10n.popularProducts),
      ],
    );
  }
}

class _SkeletonSection extends StatelessWidget {
  final String label;

  const _SkeletonSection({required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Shimmer(width: 130.sp, height: 16.sp),
        SizedBox(height: 12.sp),
        SizedBox(
          height: 200.sp,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(bottom: 15),
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 3,
            separatorBuilder: (_, __) => SizedBox(width: 12.sp),
            itemBuilder: (_, __) =>
                _Shimmer(width: 150.sp, height: 185.sp, radius: 18.r),
          ),
        ),
      ],
    );
  }
}

class _Shimmer extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const _Shimmer({required this.width, required this.height, this.radius = 8});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.borderOutlineColor,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
