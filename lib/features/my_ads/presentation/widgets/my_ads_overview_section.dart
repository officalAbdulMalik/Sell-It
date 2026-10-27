import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/my_ads/data/models/my_ads_response_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/localization/app_locale.dart';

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

final List<StatData> overviewStats = [
  StatData(
    imagePath: AppImages.view,
    value: '0',
    label: AppLocale.tr.totalViews,
    change: '0%',
    isPositive: true,
  ),
  StatData(
    imagePath: AppImages.click,
    value: '0',
    label: AppLocale.tr.totalClicks,
    change: '0%',
    isPositive: true,
  ),
  StatData(
    imagePath: AppImages.saves,
    value: '0',
    label: AppLocale.tr.totalSaves,
    change: '0%',
    isPositive: true,
  ),
  StatData(
    imagePath: AppImages.chats,
    value: '0',
    label: AppLocale.tr.totalChats,
    change: '0%',
    isPositive: true,
  ),
  StatData(
    imagePath: AppImages.leads,
    value: '0',
    label: AppLocale.tr.totalLeads,
    change: '0%',
    isPositive: true,
  ),
  StatData(
    imagePath: AppImages.rate,
    value: '0%',
    label: AppLocale.tr.convRate,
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
    final isTablet = Responsive.isTablet(context);
    final List<StatData> currentStats = overview == null
        ? overviewStats
        : [
            StatData(
              imagePath: AppImages.view,
              value: _formatNumber(overview?.totalViews ?? 0),
              label: context.l10n.totalViews,
              change: '0%',
              isPositive: true,
            ),
            StatData(
              imagePath: AppImages.click,
              value: _formatNumber(overview?.totalClicks ?? 0),
              label: context.l10n.totalClicks,
              change: '0%',
              isPositive: true,
            ),
            StatData(
              imagePath: AppImages.saves,
              value: _formatNumber(overview?.totalSaves ?? 0),
              label: context.l10n.totalSaves,
              change: '0%',
              isPositive: true,
            ),
            StatData(
              imagePath: AppImages.chats,
              value: _formatNumber(overview?.totalChats ?? 0),
              label: context.l10n.totalChats,
              change: '0%',
              isPositive: true,
            ),
            StatData(
              imagePath: AppImages.leads,
              value: _formatNumber(overview?.totalLeads ?? 0),
              label: context.l10n.totalLeads,
              change: '0%',
              isPositive: true,
            ),
            StatData(
              imagePath: AppImages.rate,
              value: overview?.conversionRate ?? '0%',
              label: context.l10n.convRate,
              change: '0%',
              isPositive: true,
            ),
          ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isTablet ? 0 : 16.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.overview,
            style: AppTextStyles.title2.copyWith(
              color: AppColors.blackTextColor,
              fontSize: isTablet ? 16.sp : 16.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: isTablet ? 10.sp : 7.sp),
          // 4-column grid on tablet, 3-column on mobile
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: currentStats.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isTablet ? 4 : 3,
              mainAxisSpacing: isTablet ? 10.sp : 5.sp,
              crossAxisSpacing: isTablet ? 10.sp : 6.sp,
              childAspectRatio: isTablet ? 1.6 : 1.2,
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
    final isTablet = Responsive.isTablet(context);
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
      padding: EdgeInsets.all(isTablet ? 12.sp : 10.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Icon + % change badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: isTablet ? 28.sp : 20.sp,
                width: isTablet ? 28.sp : 20.sp,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.containercolor,
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Image.asset(
                  data.imagePath,
                  height: isTablet ? 17.sp : 13.sp,
                  width: isTablet ? 17.sp : 13.sp,
                ),
              ),
              const Spacer(),
              Container(
                height: isTablet ? 18.sp : 14.sp,
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 8.sp : 7.sp,
                ),
                decoration: BoxDecoration(
                  color: changeBg,
                  borderRadius: BorderRadius.circular(5.r),
                ),
                child: Text(
                  data.change,
                  style: AppTextStyles.cardText.copyWith(
                    color: changeColor,
                    fontSize: isTablet ? 10.sp : 8.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          // Value
          Text(
            data.value,
            style: AppTextStyles.title2.copyWith(
              color: AppColors.blackColor,
              fontSize: isTablet ? 18.sp : 16.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          // Label
          Text(
            data.label,
            style: AppTextStyles.bodyMedium20.copyWith(
              color: AppColors.blackColor,
              fontSize: isTablet ? 12.sp : 10.sp,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
