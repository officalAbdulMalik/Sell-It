import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
    value: '12.4K',
    label: 'Total Views',
    change: '+12%',
    isPositive: true,
  ),
  StatData(
    imagePath: AppImages.click,
    value: '8,920',
    label: 'Total Clicks',
    change: '+8%',
    isPositive: true,
  ),
  StatData(
    imagePath: AppImages.saves,
    value: '1,234',
    label: 'Total Saves',
    change: '-15%',
    isPositive: false,
  ),
  StatData(
    imagePath: AppImages.chats,
    value: '489',
    label: 'Total Chats',
    change: '+14%',
    isPositive: true,
  ),
  StatData(
    imagePath: AppImages.leads,
    value: '156',
    label: 'Total Leads',
    change: '-1%',
    isPositive: false,
  ),
  StatData(
    imagePath: AppImages.rate,
    value: '3.2%',
    label: 'Conv. Rate',
    change: '+30%',
    isPositive: true,
  ),
];

// ── Overview Section Widget ─────────────────────────────────────────────
class MyAdsOverviewSection extends StatelessWidget {
  const MyAdsOverviewSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Overview',
            style: AppTextStyles.title2.copyWith(
              color: AppColors.blackTextColor,
            ),
          ),
          SizedBox(height: 7.h),
          // 3-column grid of stat cards
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: overviewStats.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10.h,
              crossAxisSpacing: 10.w,
              childAspectRatio: 1.10,
            ),
            itemBuilder: (_, i) => _OverviewCard(data: overviewStats[i]),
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
    final changeColor =
        data.isPositive ? const Color(0xFF22C55E) : const Color(0xffEF4444);
    final changeBg = data.isPositive
        ? const Color(0xFF22A96E).withValues(alpha: 0.10)
        : AppColors.redColor.withValues(alpha: 0.10);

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
      padding: EdgeInsets.all(10.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Icon + % change badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: AppColors.containercolor,
                  borderRadius: BorderRadius.circular(5.r),
                ),
                child: Image.asset(data.imagePath, height: 12.h, width: 12.w),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: changeBg,
                  borderRadius: BorderRadius.circular(5.r),
                ),
                child: Text(
                  data.change,
                  style: AppTextStyles.cardText.copyWith(
                    color: changeColor,
                    fontSize: 8.sp,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          // Value
          Text(
            data.value,
            style: AppTextStyles.title2.copyWith(color: AppColors.blackColor),
          ),
          // Label
          Text(
            data.label,
            style: AppTextStyles.bodyMedium20.copyWith(
              color: AppColors.blackColor,
            ),
          ),
        ],
      ),
    );
  }
}
