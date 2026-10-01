import 'dart:developer';
import 'dart:math' hide log;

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
      String formatChange(dynamic val) {
        if (val == null || val == 0 || val == '0' || val == 0.0) return '-';
        if (val is num) {
          return val > 0 ? '+$val' : '$val';
        }
        final s = val.toString().trim();
        if (s.isEmpty || s == '0' || s == '0%' || s == '-') return '-';
        if (!s.startsWith('+') && !s.startsWith('-')) return '+$s';
        return s;
      }

      bool isPos(dynamic val) {
        if (val is num) return val >= 0;
        final s = val.toString();
        return !s.startsWith('-');
      }

      displayStats = [
        StatData(
          imagePath: AppImages.view,
          value: a.totalViews.toString(),
          label: 'Total Views',
          change: formatChange(a.viewsChange),
          isPositive: isPos(a.viewsChange),
        ),
        StatData(
          imagePath: AppImages.click,
          value: a.clickCount.toString(),
          label: 'Total Clicks',
          change: formatChange(a.clicksChange),
          isPositive: isPos(a.clicksChange),
        ),
        StatData(
          imagePath: AppImages.saves,
          value: a.totalSaves.toString(),
          label: 'Total Saves',
          change: formatChange(a.savesChange),
          isPositive: isPos(a.savesChange),
        ),
        StatData(
          imagePath: AppImages.chats,
          value: a.chatCount.toString(),
          label: 'Total Chats',
          change: formatChange(a.chatsChange),
          isPositive: isPos(a.chatsChange),
        ),
        StatData(
          imagePath: AppImages.leads,
          value: a.totalLeads.toString(),
          label: 'Total Leads',
          change: formatChange(a.leadsChange),
          isPositive: isPos(a.leadsChange),
        ),
        StatData(
          imagePath: AppImages.rate,
          value: a.conversionRate,
          label: 'Conv. Rate',
          change: formatChange(a.convRateChange),
          isPositive: isPos(a.convRateChange),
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
              childAspectRatio: isTablet ? 1.25 : 1.0,
            ),
            itemBuilder: (_, i) => AnalyticCard(data: displayStats[i]),
          ),

          SizedBox(height: isTablet ? 16.sp : 24.sp),

          // ── View this week ──────────────────────────────────────────
          Container(
            height: isTablet ? 220.sp : 210.sp,
            width: double.infinity,
            padding: EdgeInsets.all(isTablet ? 14.sp : 16.sp),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(isTablet ? 12.r : 16.r),
              boxShadow: [
                BoxShadow(
                  color: AppColors.titleTextColor.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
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
    final weeklyList = detailResponse?.weeklyData.isNotEmpty == true
        ? detailResponse!.weeklyData
        : (detailResponse?.analytics?.weeklyData ??
              const <AdWeeklyDataModel>[]);

    final List<double> viewsData;
    final List<String> labels;

    if (weeklyList.isNotEmpty) {
      viewsData = weeklyList.map((e) => e.views.toDouble()).toList();
      labels = weeklyList
          .map(
            (e) => e.day.isNotEmpty ? e.day : (e.date.isNotEmpty ? e.date : ''),
          )
          .toList();
    } else if (detailResponse?.analytics?.weeklyViews.isNotEmpty == true) {
      viewsData = detailResponse!.analytics!.weeklyViews;
      labels = const ['Mon', 'Tues', 'Web', 'Thurs', 'Fri', 'Sat', 'Sun'];
    } else {
      viewsData = const [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0];
      labels = const ['Mon', 'Tues', 'Web', 'Thurs', 'Fri', 'Sat', 'Sun'];
    }

    return WeeklyChart(data: viewsData, labels: labels);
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.title2.copyWith(
              fontSize: isTablet ? 16.sp : 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.titleTextColor,
            ),
          ),
          Text(
            data.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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

class WeeklyChart extends StatefulWidget {
  final List<double> data;
  final List<String> labels;
  const WeeklyChart({super.key, required this.data, required this.labels});

  @override
  State<WeeklyChart> createState() => _WeeklyChartState();
}

class _WeeklyChartState extends State<WeeklyChart> {
  int? _touchedIndex;

  @override
  void didUpdateWidget(covariant WeeklyChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.data != oldWidget.data) {
      _touchedIndex = null;
    }
  }

  String _formatDay(String raw) {
    final lower = raw.trim().toLowerCase();
    if (lower == 'mon' || lower == 'monday') return 'Mon';
    if (lower == 'tue' || lower == 'tues' || lower == 'tuesday') return 'Tues';
    if (lower == 'wed' || lower == 'web' || lower == 'wednesday') return 'Web';
    if (lower == 'thu' || lower == 'thurs' || lower == 'thursday')
      return 'Thurs';
    if (lower == 'fri' || lower == 'friday') return 'Fri';
    if (lower == 'sat' || lower == 'saturday') return 'Sat';
    if (lower == 'sun' || lower == 'sunday') return 'Sun';
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) return const SizedBox.expand();

    final List<double> chartData = List.from(widget.data);
    final List<String> chartLabels = List.from(widget.labels);

    while (chartData.length < 7) {
      chartData.add(0.0);
    }
    while (chartLabels.length < chartData.length) {
      chartLabels.add('');
    }

    final count = chartData.length;
    final maxVal = chartData.reduce(max);
    final double maxY = maxVal == 0 ? 10.0 : (maxVal * 1.35);
    final double minY = maxVal == 0 ? -1.0 : -(maxVal * 0.08);

    // Pick peak index by default (highest value spot, like 500 on Friday)
    int peakIndex = 0;
    double highest = -1.0;
    for (int i = 0; i < count; i++) {
      if (chartData[i] > highest) {
        highest = chartData[i];
        peakIndex = i;
      }
    }
    if (highest <= 0) {
      peakIndex = min(4, count - 1); // default Friday/middle if all 0
    }

    final activeIndex = (_touchedIndex != null && _touchedIndex! < count)
        ? _touchedIndex!
        : peakIndex;

    final spots = List.generate(
      count,
      (i) => FlSpot(i.toDouble(), chartData[i]),
    );

    final lineBarData = LineChartBarData(
      spots: spots,
      isCurved: false,
      color: const Color(0xFF4C6FFF),
      barWidth: 3.2,
      isStrokeCapRound: true,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(show: false),
    );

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
              reservedSize: 28.sp,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= chartLabels.length) {
                  return const SizedBox();
                }
                final label = _formatDay(chartLabels[index]);
                return Padding(
                  padding: EdgeInsets.only(top: 8.sp),
                  child: Text(
                    label,
                    style: TextStyle(
                      color: const Color(0xFF6B7280),
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w500,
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
        maxX: (count - 1).toDouble(),
        minY: minY,
        maxY: maxY,
        showingTooltipIndicators: [
          ShowingTooltipIndicators([
            LineBarSpot(lineBarData, 0, spots[activeIndex]),
          ]),
        ],
        lineBarsData: [lineBarData],
        lineTouchData: LineTouchData(
          enabled: true,
          handleBuiltInTouches: false,
          touchCallback: (FlTouchEvent event, LineTouchResponse? response) {
            if (response != null &&
                response.lineBarSpots != null &&
                response.lineBarSpots!.isNotEmpty) {
              final spotIdx = response.lineBarSpots!.first.spotIndex;
              if (spotIdx != _touchedIndex && spotIdx >= 0 && spotIdx < count) {
                setState(() {
                  _touchedIndex = spotIdx;
                });
              }
            }
          },
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => const Color(0xFFDCEBFE),
            tooltipBorderRadius: BorderRadius.circular(8.r),
            tooltipPadding: EdgeInsets.symmetric(
              horizontal: 10.sp,
              vertical: 4.sp,
            ),
            tooltipMargin: 8.sp,
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
              return touchedBarSpots.map((barSpot) {
                return LineTooltipItem(
                  barSpot.y.toInt().toString(),
                  TextStyle(
                    color: const Color(0xFF4C6FFF),
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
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
