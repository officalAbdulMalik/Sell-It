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


class StatData {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final String change;
  final bool isPositive;

  const StatData({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.change,
    required this.isPositive,
  });
}

const List<StatData> analyticsStats = [
  StatData(
    icon: Icons.remove_red_eye_outlined,
    iconColor: Color(0xFF4C6FFF),
    value: '12.4K',
    label: 'Total Views',
    change: '+12%',
    isPositive: true,
  ),
  StatData(
    icon: Icons.ads_click_outlined,
    iconColor: Color(0xFF00B8D9),
    value: '8,920',
    label: 'Total Clicks',
    change: '+5%',
    isPositive: true,
  ),
  StatData(
    icon: Icons.favorite_outline,
    iconColor: Color(0xFFFF3B30),
    value: '1,234',
    label: 'Total Saves',
    change: '-15%',
    isPositive: false,
  ),
  StatData(
    icon: Icons.chat_bubble_outline,
    iconColor: Color(0xFF34C98A),
    value: '489',
    label: 'Total Chats',
    change: '+14%',
    isPositive: true,
  ),
  StatData(
    icon: Icons.send_outlined,
    iconColor: Color(0xFF8B5CF6),
    value: '156',
    label: 'Total Leads',
    change: '-11%',
    isPositive: false,
  ),
  StatData(
    icon: Icons.bar_chart_outlined,
    iconColor: Color(0xFFFF9500),
    value: '3.2%',
    label: 'Conv. Rate',
    change: '+30%',
    isPositive: true,
  ),
];

const List<double> weeklyData = [120, 200, 170, 340, 500, 280, 150];

const List<String> weekDays = [
  'Mon',
  'Tues',
  'Web',
  'Thurs',
  'Fri',
  'Sat',
  'Sun',
];