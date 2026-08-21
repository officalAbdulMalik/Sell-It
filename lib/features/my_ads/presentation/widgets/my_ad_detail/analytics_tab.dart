import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';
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

    final isTablet = Responsive.isTablet(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isTablet ? 0.sp : 16.sp,
        0.sp,
        isTablet ? 0.sp : 16.sp,
        0,
      ),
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
              crossAxisCount: 3,
              mainAxisSpacing: isTablet ? 10.sp : 10.sp,
              crossAxisSpacing: isTablet ? 10.sp : 10.sp,
              childAspectRatio: isTablet ? 1.25 : 1.10,
            ),
            itemBuilder: (_, i) => AnalyticCard(data: displayStats[i]),
          ),

          SizedBox(height: isTablet ? 16.sp : 24.sp),

          // ── View this week ──────────────────────────────────────────
          Container(
            height: isTablet ? 190.sp : 183.sp,
            width: double.infinity,
            padding: EdgeInsets.all(isTablet ? 14.sp : 16.sp),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(isTablet ? 12.r : 16.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'View this week',
                  style: AppTextStyles.title2.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: isTablet ? 16.sp : 16.sp,
                    color: AppColors.titleTextColor,
                  ),
                ),
                SizedBox(height: isTablet ? 10.sp : 12.sp),
                Expanded(child: _buildWeeklyChart()),
              ],
            ),
          ),
          SizedBox(height: isTablet ? 20.sp : 70.sp),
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
              size: 40.sp,
              color: AppColors.cardLightTextColor.withValues(alpha: 0.5),
            ),
            SizedBox(height: 8.sp),
            Text(
              'No views recorded yet this week',
              style: AppTextStyles.descriptions.copyWith(
                color: AppColors.cardLightTextColor,
                fontSize: 12.sp,
              ),
            ),
          ],
        ),
      );
    }
    return WeeklyChart(
      data: apiWeekly.map((e) => e.toDouble()).toList(),
      labels: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    );
  }
}

// ── Analytic Card ───────────────────────────────────────────────────────────
class AnalyticCard extends StatelessWidget {
  final StatData data;
  const AnalyticCard({super.key, required this.data});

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
        borderRadius: BorderRadius.circular(isTablet ? 12.r : 12.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.titleTextColor.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(isTablet ? 10.sp : 10.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: isTablet ? 24.sp : 20.sp,
                width: isTablet ? 24.sp : 20.sp,
                padding: EdgeInsets.all(isTablet ? 4.sp : 5.sp),
                decoration: BoxDecoration(
                  color: AppColors.containercolor, // #D5E9FF
                  borderRadius: BorderRadius.circular(isTablet ? 6.r : 7.r),
                ),
                child: Image.asset(
                  data.imagePath,
                  color: AppColors.stepperTextColor,
                  fit: BoxFit.contain,
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 6.sp : 5.sp,
                  vertical: isTablet ? 2.sp : 2.sp,
                ),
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
                    fontSize: isTablet ? 10.sp : 9.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: isTablet ? 4.sp : 6.sp),
          Text(
            data.value,
            style: AppTextStyles.title2.copyWith(
              fontSize: isTablet ? 16.sp : 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.titleTextColor,
            ),
          ),
          Text(
            data.label,
            style: AppTextStyles.cardText.copyWith(
              color: AppColors.cardLightTextColor,
              fontSize: isTablet ? 11.sp : 10.sp,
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
              reservedSize: 22.sp,
              interval: 1,
              getTitlesWidget: (value, meta) {
                if (value < 0 || value >= labels.length) {
                  return const SizedBox();
                }
                final label = labels[value.toInt()];
                // Mockup adjustment
                final displayLabel = label == 'Wed' ? 'Web' : label;
                return Padding(
                  padding: EdgeInsets.only(top: 8.sp),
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
