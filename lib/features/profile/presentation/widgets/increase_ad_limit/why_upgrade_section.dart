import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/l10n/app_localizations.dart';

class WhyUpgradeSection extends StatelessWidget {
  const WhyUpgradeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.whyUpgradeTitle,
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
              title: l10n.reachMoreBuyers,
              subtitle: l10n.getInFrontOfShoppers,
            ),
            _buildGridItem(
              imagePath: AppImages.grow,
              bgColor: AppColors.containercolor,
              title: l10n.growPresence,
              subtitle: l10n.buildBiggerStore,
            ),
            _buildGridItem(
              imagePath: AppImages.moreSales,
              bgColor: const Color(0xFFECFDF5),
              title: l10n.moreSalesChances,
              subtitle: l10n.listingOpportunity,
            ),
            _buildGridItem(
              imagePath: AppImages.waitingLimits,
              bgColor: const Color(0xFFEDE1FF),
              title: l10n.noWaitingLimits,
              subtitle: l10n.postInstantly,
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
            height: 40.h,
            width: 40.w,
            alignment: Alignment.center,
            //  padding: EdgeInsets.symmetric(vertical: 14.w, horizontal: 14.h),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(11.r),
            ),
            child: Image.asset(imagePath, height: 22.w, width: 22.w),
          ),
          SizedBox(height: 10.h),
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
