import 'dart:math';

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
          value: a.shareCount.toString(),
          label: 'Total Shares',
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
                Expanded(
                  child: _buildWeeklyChart(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart() {
    final apiWeekly = detailResponse?.analytics?.weeklyViews ?? [];
    if (apiWeekly.isEmpty) {
      // API hasn't returned weekly data yet — show a friendly placeholder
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
  const WeeklyChart({required this.data, required this.labels});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: LinePainter(data: data, labels: labels),
      child: const SizedBox.expand(),
    );
  }
}

class LinePainter extends CustomPainter {
  final List<double> data;
  final List<String> labels;

  LinePainter({required this.data, required this.labels});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    const double labelHeight = 20;
    const double topPadding = 30;
    final chartHeight = size.height - labelHeight - topPadding;
    final chartWidth = size.width;
    final maxVal = data.reduce(max);

    final stepX = chartWidth / (data.length - 1);

    // Convert data to points
    List<Offset> points = [];
    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      final y = topPadding + chartHeight * (1 - data[i] / maxVal);
      points.add(Offset(x, y));
    }

    // ── Gradient fill removed as per design ──────────────────────────

    // ── Line ─────────────────────────────────────────────────────────
    final linePaint = Paint()
      ..color = const Color(0xFF4C6FFF)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final linePath = Path();
    linePath.moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(linePath, linePaint);

    // ── Tooltip on max point ──────────────────────────────────────────
    final maxIndex = data.indexOf(maxVal);
    final maxPt = points[maxIndex];

    // Tooltip bubble
    final tooltipText = maxVal.toInt().toString();
    final tpStyle = TextStyle(
      color: AppColors.stepperTextColor,
      fontSize: 10.sp,
      fontWeight: FontWeight.w600,
      fontFamily: 'PlusJakartaSans',
      letterSpacing: 0.18,
      height: 1.0,
    );
    final tpPainter = TextPainter(
      text: TextSpan(text: tooltipText, style: tpStyle),
      textDirection: TextDirection.ltr,
    )..layout();

    final tpW = 52.w;
    final tpH = 30.h;
    final tpLeft = (maxPt.dx - tpW / 2).clamp(0.0, size.width - tpW);
    final tpTop = maxPt.dy - tpH - 10.h;

    final tpBgColor = AppColors.containercolor;

    final tpRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(tpLeft.toDouble(), tpTop, tpW, tpH),
      Radius.circular(6.r),
    );

    final arrowPath = Path();
    arrowPath.moveTo(maxPt.dx - 6.w, tpTop + tpH);
    arrowPath.lineTo(maxPt.dx + 6.w, tpTop + tpH);
    arrowPath.lineTo(maxPt.dx, tpTop + tpH + 6.h);
    arrowPath.close();

    final fullTooltipPath = Path()
      ..addRRect(tpRect)
      ..addPath(arrowPath, Offset.zero);

    // Shadow
    canvas.drawPath(
      fullTooltipPath.shift(const Offset(0, 2)),
      Paint()
        ..color = const Color(0xFF040622).withValues(alpha: 0.0566)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          5,
        ), // sigma approx blurRadius / 2
    );

    // Bubble and arrow body
    canvas.drawPath(fullTooltipPath, Paint()..color = tpBgColor);

    // Text centered in the bubble
    tpPainter.paint(
      canvas,
      Offset(
        tpLeft + (tpW - tpPainter.width) / 2,
        tpTop + (tpH - tpPainter.height) / 2,
      ),
    );

    // ── X-axis labels ─────────────────────────────────────────────────
    final labelStyle = TextStyle(
      color: const Color(0xFF8B8E97),
      fontSize: 10,
      fontFamily: 'PlusJakartaSans',
    );
    for (int i = 0; i < labels.length; i++) {
      final lp = TextPainter(
        text: TextSpan(text: labels[i], style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      lp.paint(
        canvas,
        Offset(points[i].dx - lp.width / 2, size.height - labelHeight + 4),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
