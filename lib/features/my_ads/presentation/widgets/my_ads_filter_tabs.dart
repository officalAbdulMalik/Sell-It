import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/my_ads/presentation/utils/my_ads_l10n.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class MyAdsFilterTabs extends StatelessWidget {
  final TabController controller;
  final List<String> tabs;
  final bool isTablet;
  final bool isLandscape;

  const MyAdsFilterTabs({
    super.key,
    required this.controller,
    required this.tabs,
    this.isTablet = false,
    this.isLandscape = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isTablet) {
      return Container(
        height: 44.sp,
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: TabBar(
          controller: controller,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          padding: EdgeInsets.symmetric(horizontal: 16.sp),
          labelPadding: EdgeInsets.symmetric(horizontal: 16.sp),
          indicator: UnderlineTabIndicator(
            borderSide: BorderSide(
              color: AppColors.stepperTextColor,
              width: 3.sp,
            ),
            insets: EdgeInsets.symmetric(horizontal: -4.sp),
          ),
          labelColor: AppColors.stepperTextColor,
          unselectedLabelColor: AppColors.TabColor,
          labelStyle: AppTextStyles.title1.copyWith(
            color: AppColors.stepperTextColor,
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: AppTextStyles.title1.copyWith(
            color: AppColors.TabColor,
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
          ),
          dividerColor: Colors.transparent,
          dividerHeight: 0,
          tabs: tabs
              .map(
                (t) => Tab(text: MyAdsL10n.tab(context.l10n, t), height: 44.sp),
              )
              .toList(),
        ),
      );
    }

    return Container(
      height: isLandscape ? 35 : 35.sp,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.zero,
        border: Border.all(
          color: AppColors.whiteColor.withValues(alpha: 0.7),
          width: 1,
        ),
      ),
      child: TabBar(
        controller: controller,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        padding: EdgeInsets.symmetric(horizontal: 16.sp),
        labelPadding: EdgeInsets.symmetric(horizontal: 14.sp),
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(color: AppColors.stepperTextColor, width: 2.5),
          insets: EdgeInsets.symmetric(horizontal: -4.sp),
        ),
        labelColor: AppColors.stepperTextColor,
        unselectedLabelColor: AppColors.TabColor,
        labelStyle: AppTextStyles.title1.copyWith(
          color: AppColors.stepperTextColor,
          fontSize: 11.sp,
        ),
        unselectedLabelStyle: AppTextStyles.title1.copyWith(
          color: AppColors.TabColor,
          fontSize: 11.sp,
        ),
        dividerColor: AppColors.borderOutlineColor,
        dividerHeight: 1,
        tabs: tabs
            .map(
              (t) => Tab(
                text: MyAdsL10n.tab(context.l10n, t),
                height: isLandscape ? 36 : 36.sp,
              ),
            )
            .toList(),
      ),
    );
  }
}
