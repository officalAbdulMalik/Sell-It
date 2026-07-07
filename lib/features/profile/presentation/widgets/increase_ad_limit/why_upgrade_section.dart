import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WhyUpgradeSection extends StatelessWidget {
  const WhyUpgradeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Why upgrade',
          style: AppTextStyles.profileTitle.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.limitColor,
          ),
        ),
        SizedBox(height: 10.h),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12.h,
          crossAxisSpacing: 12.w,
          childAspectRatio: 1.25,
          children: [
            _buildGridItem(
              imagePath: AppImages.moreBuyer,
              bgColor: const Color(0xFFFFF3ED),
              title: 'Reach more buyers',
              subtitle: 'Get in front of more shoppers',
            ),
            _buildGridItem(
              imagePath: AppImages.grow,
              bgColor: AppColors.containercolor,
              title: 'Grow your presence',
              subtitle: 'Build a bigger store front',
            ),
            _buildGridItem(
              imagePath: AppImages.moreSales,
              bgColor: const Color(0xFFECFDF5),
              title: 'More sales chances',
              subtitle: 'Every listing is an opportunity',
            ),
            _buildGridItem(
              imagePath: AppImages.waitingLimits,
              bgColor: const Color(0xFFEDE1FF),
              title: 'No waiting limits',
              subtitle: 'Post instantly, anytime',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGridItem({
    required String imagePath,
    required Color bgColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.borderOutlineColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(9.w),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(11.r),
            ),
            child: Image.asset(imagePath, height: 22.w, width: 22.w),
          ),
          const Spacer(),
          Text(
            title,
            style: AppTextStyles.profileTitle.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.limitColor,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            subtitle,
            style: AppTextStyles.profileSubtitle.copyWith(
              fontSize: 11.sp,
              color: AppColors.adsTextColor,
            ),
          ),
        ],
      ),
    );
  }
}
