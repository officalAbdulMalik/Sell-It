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
          icon: Icons.remove_red_eye_outlined,
          iconColor: const Color(0xFF4C6FFF),
          value: a.clickCount.toString(),
          label: 'Total Views',
          change: '-',
          isPositive: true,
        ),
        StatData(
          icon: Icons.ads_click_outlined,
          iconColor: const Color(0xFF00B8D9),
          value: a.clickCount.toString(),
          label: 'Total Clicks',
          change: '-',
          isPositive: true,
        ),
        StatData(
          icon: Icons.favorite_outline,
          iconColor: const Color(0xFFFF3B30),
          value: a.shareCount.toString(),
          label: 'Total Shares',
          change: '-',
          isPositive: true,
        ),
        StatData(
          icon: Icons.chat_bubble_outline,
          iconColor: const Color(0xFF34C98A),
          value: a.chatCount.toString(),
          label: 'Total Chats',
          change: '-',
          isPositive: true,
        ),
        StatData(
          icon: Icons.send_outlined,
          iconColor: const Color(0xFF8B5CF6),
          value: a.totalLeads.toString(),
          label: 'Total Leads',
          change: '-',
          isPositive: true,
        ),
        StatData(
          icon: Icons.bar_chart_outlined,
          iconColor: const Color(0xFFFF9500),
          value: a.conversionRate,
          label: 'Conv. Rate',
          change: '-',
          isPositive: true,
        ),
      ];
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── 3-col stats grid ────────────────────────────────────────
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: displayStats.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10.h,
              crossAxisSpacing: 10.w,
              childAspectRatio: 1.10,
            ),
            itemBuilder: (_, i) => AnalyticCard(data: displayStats[i]),
          ),

          SizedBox(height: 24.h),

          // ── View this week ──────────────────────────────────────────
          Text(
            'View this week',
            style: AppTextStyles.title2.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.titleTextColor,
            ),
          ),
          SizedBox(height: 16.h),
          SizedBox(
            height: 160.h,
            child: WeeklyChart(data: weeklyData, labels: weekDays),
          ),
        ],
      ),
    );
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
                padding: EdgeInsets.all(5.w),
                decoration: BoxDecoration(
                  color: AppColors.containercolor, // #D5E9FF
                  borderRadius: BorderRadius.circular(7.r),
                ),
                child: Icon(
                  data.icon,
                  size: 14.sp,
                  color: AppColors.stepperTextColor,
                ), // #4C6FFF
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

    // ── Gradient fill ────────────────────────────────────────────────
    final path = Path();
    path.moveTo(points.first.dx, size.height - labelHeight);
    for (final pt in points) {
      path.lineTo(pt.dx, pt.dy);
    }
    path.lineTo(points.last.dx, size.height - labelHeight);
    path.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF4C6FFF).withValues(alpha: 0.15),
          const Color(0xFF4C6FFF).withValues(alpha: 0.00),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(path, fillPaint);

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
      final prev = points[i - 1];
      final curr = points[i];
      final cpX = (prev.dx + curr.dx) / 2;
      linePath.cubicTo(cpX, prev.dy, cpX, curr.dy, curr.dx, curr.dy);
    }
    canvas.drawPath(linePath, linePaint);

    // ── Tooltip on max point ──────────────────────────────────────────
    final maxIndex = data.indexOf(maxVal);
    final maxPt = points[maxIndex];

    // Dot
    canvas.drawCircle(maxPt, 5, Paint()..color = const Color(0xFF4C6FFF));
    canvas.drawCircle(
      maxPt,
      8,
      Paint()
        ..color = const Color(0xFF4C6FFF).withValues(alpha: 0.20)
        ..style = PaintingStyle.fill,
    );

    // Tooltip bubble
    const tooltipText = '500';
    final tpStyle = TextStyle(
      color: const Color(0xFF4C6FFF),
      fontSize: 11,
      fontWeight: FontWeight.w700,
      fontFamily: 'PlusJakartaSans',
    );
    final tpPainter = TextPainter(
      text: TextSpan(text: tooltipText, style: tpStyle),
      textDirection: TextDirection.ltr,
    )..layout();

    final tpW = tpPainter.width + 16;
    final tpH = tpPainter.height + 8;
    final tpLeft = (maxPt.dx - tpW / 2).clamp(0.0, size.width - tpW);
    final tpTop = maxPt.dy - tpH - 10;

    final tpBgColor = const Color(0xFF4C6FFF).withValues(alpha: 0.15);

    final tpRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(tpLeft.toDouble(), tpTop, tpW, tpH),
      const Radius.circular(6),
    );

    // Bubble body
    canvas.drawRRect(tpRect, Paint()..color = tpBgColor);

    // Arrow pointing down
    final arrowPath = Path();
    arrowPath.moveTo(maxPt.dx - 5, tpTop + tpH);
    arrowPath.lineTo(maxPt.dx + 5, tpTop + tpH);
    arrowPath.lineTo(maxPt.dx, tpTop + tpH + 5);
    arrowPath.close();
    canvas.drawPath(arrowPath, Paint()..color = tpBgColor);

    tpPainter.paint(canvas, Offset(tpLeft + 8, tpTop + 4));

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
