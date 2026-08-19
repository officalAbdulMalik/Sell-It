import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:video_player/video_player.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_recommended_section.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/stat_data.dart';
import 'package:cell_it/core/utils/responsive.dart';

class AnalyticsTab extends StatelessWidget {
  final MyAdModel ad;
  final MyAdDetailResponseModel? detailResponse;
  const AnalyticsTab({super.key, required this.ad, this.detailResponse});

  @override
  Widget build(BuildContext context) {
    List<StatData> displayStats = analyticsStats;

    if (detailResponse?.analytics != null) {
      final a = detailResponse!.analytics!;
      displayStats = [
        StatData(
          imagePath: AppImages.view,
          value: a.totalViews.toString(),
          label: 'Total Views',
          change: '-',
          isPositive: true,
        ),
        StatData(
          imagePath: AppImages.click,
          value: a.clickCount.toString(),
          label: 'Total Clicks',
          change: '-',
          isPositive: true,
        ),
        StatData(
          imagePath: AppImages.saves,
          value: a.totalSaves.toString(),
          label: 'Total Saves',
          change: '-',
          isPositive: true,
        ),
        StatData(
          imagePath: AppImages.chats,
          value: a.chatCount.toString(),
          label: 'Total Chats',
          change: '-',
          isPositive: true,
        ),
        StatData(
          imagePath: AppImages.leads,
          value: a.totalLeads.toString(),
          label: 'Total Leads',
          change: '-',
          isPositive: true,
        ),
        StatData(
          imagePath: AppImages.rate,
          value: a.conversionRate,
          label: 'Conv. Rate',
          change: '-',
          isPositive: true,
        ),
      ];
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0.h, 16.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── 3-col stats grid ────────────────────────────────────────
          GridView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: displayStats.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: Responsive.isTablet(context) ? 2 : 3,
              mainAxisSpacing: 10.h,
              crossAxisSpacing: Responsive.isTablet(context) ? 14.w : 10.w,
              childAspectRatio: Responsive.isTablet(context) ? 1.75 : 1.10,
            ),
            itemBuilder: (_, i) => AnalyticCard(data: displayStats[i]),
          ),

          SizedBox(height: 24.h),

          // ── View this week ──────────────────────────────────────────
          Container(
            height: 183.h,
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'View this week',
                  style: AppTextStyles.title2.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                    letterSpacing: -0.78,
                    height: 26 / 16,
                    color: AppColors.titleTextColor,
                  ),
                ),
                SizedBox(height: 12.h),
                Expanded(child: _buildWeeklyChart()),
              ],
            ),
          ),
          SizedBox(height: 70.h),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart() {
    final apiWeekly = detailResponse?.analytics?.weeklyViews ?? [];
    final bool isAllZeros = apiWeekly.every((e) => e == 0);
    if (apiWeekly.isEmpty || isAllZeros) {
      // API hasn't returned weekly data yet, or all data for this week is zero
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bar_chart_rounded,
              size: 36.sp,
              color: AppColors.cardLightTextColor.withValues(alpha: 0.4),
            ),
            SizedBox(height: 6.h),
            Text(
              'No weekly data available yet',
              style: AppTextStyles.cardText.copyWith(
                color: AppColors.cardLightTextColor,
                fontSize: 11.sp,
              ),
            ),
          ],
        ),
      );
    }
    return WeeklyChart(data: apiWeekly, labels: weekDays);
  }
}

class AnalyticCard extends StatelessWidget {
  final StatData data;
  const AnalyticCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final changeColor = data.isPositive
        ? AppColors.activeStatusColor
        : AppColors.redColor1;
    final changeBg = data.isPositive
        ? AppColors.reactoveColor
        : AppColors.bannerColor1;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.titleTextColor.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(10.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 20.h,
                width: 20.w,
                padding: EdgeInsets.all(5.w),
                decoration: BoxDecoration(
                  color: AppColors.containercolor, // #D5E9FF
                  borderRadius: BorderRadius.circular(7.r),
                ),
                child: Image.asset(
                  data.imagePath,
                  color: AppColors.stepperTextColor,
                  fit: BoxFit.contain,
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: changeBg,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  data.change,
                  style: AppTextStyles.cardText.copyWith(
                    color: data.change == '-'
                        ? AppColors.stepperTextColor
                        : changeColor,
                    fontSize: 9.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            data.value,
            style: AppTextStyles.title2.copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.titleTextColor,
            ),
          ),
          Text(
            data.label,
            style: AppTextStyles.cardText.copyWith(
              color: AppColors.cardLightTextColor,
              fontSize: 10.sp,
            ),
          ),
        ],
      ),
    );
  }
}

class WeeklyChart extends StatelessWidget {
  final List<double> data;
  final List<String> labels;
  const WeeklyChart({super.key, required this.data, required this.labels});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.expand();

    // Ensure data length is up to 7
    final List<double> chartData = List.from(data);
    while (chartData.length < 7) {
      chartData.add(0.0);
    }

    final maxVal = chartData.reduce(max);
    final maxY = maxVal == 0 ? 10.0 : maxVal + (maxVal * 0.2);

    final spots = List.generate(7, (i) => FlSpot(i.toDouble(), chartData[i]));

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22.h,
              interval: 1,
              getTitlesWidget: (value, meta) {
                if (value < 0 || value >= labels.length) {
                  return const SizedBox();
                }
                final label = labels[value.toInt()];
                // Mockup adjustment
                final displayLabel = label == 'Wed' ? 'Web' : label;
                return Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Text(
                    displayLabel,
                    style: const TextStyle(
                      color: Color(0xFF8B8E97),
                      fontSize: 10,
                      fontFamily: 'PlusJakartaSans',
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: 6,
        minY: 0,
        maxY: maxY,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: false,
            color: const Color(0xFF4C6FFF),
            barWidth: 2.5,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(show: false),
          ),
        ],
        lineTouchData: LineTouchData(
          handleBuiltInTouches: true,
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => const Color(0xFFD5E9FF),
            tooltipBorderRadius: BorderRadius.circular(6.r),
            getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
              return touchedBarSpots.map((barSpot) {
                return LineTooltipItem(
                  barSpot.y.toInt().toString(),
                  TextStyle(
                    color: const Color(0xFF4C6FFF),
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'PlusJakartaSans',
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }
}
