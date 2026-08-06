import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/my_ads/data/models/my_ads_response_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/responsive.dart';

// ── Overview stat data model ───────────────────────────────────────────────
class StatData {
  final String imagePath;
  final String value;
  final String label;
  final String change; // e.g. '+12%'
  final bool isPositive;

  const StatData({
    required this.imagePath,
    required this.value,
    required this.label,
    required this.change,
    required this.isPositive,
  });
}

const List<StatData> overviewStats = [
  StatData(
    imagePath: AppImages.view,
    value: '0',
    label: 'Total Views',
    change: '0%',
    isPositive: true,
  ),
  StatData(
    imagePath: AppImages.click,
    value: '0',
    label: 'Total Clicks',
    change: '0%',
    isPositive: true,
  ),
  StatData(
    imagePath: AppImages.saves,
    value: '0',
    label: 'Total Saves',
    change: '0%',
    isPositive: true,
  ),
  StatData(
    imagePath: AppImages.chats,
    value: '0',
    label: 'Total Chats',
    change: '0%',
    isPositive: true,
  ),
  StatData(
    imagePath: AppImages.leads,
    value: '0',
    label: 'Total Leads',
    change: '0%',
    isPositive: true,
  ),
  StatData(
    imagePath: AppImages.rate,
    value: '0%',
    label: 'Conv. Rate',
    change: '0%',
    isPositive: true,
  ),
];

// ── Overview Section Widget ─────────────────────────────────────────────
class MyAdsOverviewSection extends StatelessWidget {
  final MyAdsOverview? overview;

  const MyAdsOverviewSection({super.key, this.overview});

  String _formatNumber(int val) {
    if (val >= 1000) {
      return '${(val / 1000).toStringAsFixed(1)}K';
    }
    return val.toString();
  }

  @override
  Widget build(BuildContext context) {
    final List<StatData> currentStats = overview == null
        ? overviewStats
        : [
            StatData(
              imagePath: AppImages.view,
              value: _formatNumber(overview!.totalViews),
              label: 'Total Views',
              change: '+0%',
              isPositive: true,
            ),
            StatData(
              imagePath: AppImages.click,
              value: _formatNumber(overview!.totalClicks),
              label: 'Total Clicks',
              change: '+0%',
              isPositive: true,
            ),
            StatData(
              imagePath: AppImages.saves,
              value: _formatNumber(overview!.totalSaves),
              label: 'Total Saves',
              change: '+0%',
              isPositive: true,
            ),
            StatData(
              imagePath: AppImages.chats,
              value: _formatNumber(overview!.totalChats),
              label: 'Total Chats',
              change: '+0%',
              isPositive: true,
            ),
            StatData(
              imagePath: AppImages.leads,
              value: _formatNumber(overview!.totalLeads),
              label: 'Total Leads',
              change: '+0%',
              isPositive: true,
            ),
            StatData(
              imagePath: AppImages.rate,
              value: overview!.conversionRate,
              label: 'Conv. Rate',
              change: '+0%',
              isPositive: true,
            ),
          ];

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.isTablet(context) ? 33.w : 24.w,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Overview',
            style: Responsive.isTablet(context)
                ? AppTextStyles.title.copyWith(fontSize: 20.sp)
                : AppTextStyles.title2.copyWith(
                    color: AppColors.blackTextColor,
                    fontSize: 16.sp,
                  ),
          ),
          SizedBox(height: 7.h),
          // 3-column grid of stat cards
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: currentStats.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: Responsive.isTablet(context) ? 8.h : 5.h,
              crossAxisSpacing: Responsive.isTablet(context) ? 43.w : 6.w,
              childAspectRatio: Responsive.isTablet(context) ? 1.8 : 1.2,
            ),
            itemBuilder: (_, i) => _OverviewCard(data: currentStats[i]),
          ),
        ],
      ),
    );
  }
}

// ── Overview stat card ──────────────────────────────────────────────────────
class _OverviewCard extends StatelessWidget {
  final StatData data;
  const _OverviewCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final changeColor = data.isPositive
        ? const Color(0xFF22C55E)
        : const Color(0xffEF4444);
    final changeBg = data.isPositive
        ? AppColors.reactoveColor
        : AppColors.bannerColor1;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.black5pacity,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(
        vertical: Responsive.isTablet(context) ? 8.h : 10.h,
        horizontal: Responsive.isTablet(context) ? 8.w : 10.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        //  mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Icon + % change badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: Responsive.isTablet(context) ? 32.h : 20.h,
                width: Responsive.isTablet(context) ? 32.w : 20.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.containercolor,
                  borderRadius: BorderRadius.circular(5.r),
                ),
                child: Image.asset(
                  data.imagePath,
                  height: Responsive.isTablet(context) ? 18.h : 13.h,
                  width: Responsive.isTablet(context) ? 18.w : 13.w,
                ),
              ),
              const Spacer(),
              Container(
                height: Responsive.isTablet(context) ? 21.h : 14.h,
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.isTablet(context) ? 8.w : 7.w,
                ),
                decoration: BoxDecoration(
                  color: changeBg,
                  borderRadius: BorderRadius.circular(5.r),
                ),
                child: Text(
                  data.change,
                  style: AppTextStyles.cardText.copyWith(
                    color: changeColor,
                    fontSize: Responsive.isTablet(context) ? 11.sp : 8.sp,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(flex: 2),
          // Value
          Text(
            data.value,
            style: AppTextStyles.title2.copyWith(
              color: AppColors.blackColor,
              fontSize: Responsive.isTablet(context) ? 22.sp : 16.sp,
            ),
          ),
          // Label
          const Spacer(flex: 1),
          Text(
            data.label,
            style: AppTextStyles.bodyMedium20.copyWith(
              color: AppColors.blackColor,
              fontSize: Responsive.isTablet(context) ? 13.sp : 10.sp,
            ),
          ),
        ],
      ),
    );
  }
}
