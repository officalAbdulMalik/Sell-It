import 'package:cell_it/configs/app_images/app_images.dart';

class StatData {
  final String imagePath;
  final String value;
  final String label;
  final String change;
  final bool isPositive;

  const StatData({
    required this.imagePath,
    required this.value,
    required this.label,
    required this.change,
    required this.isPositive,
  });
}

const List<StatData> analyticsStats = [
  StatData(
    imagePath: AppImages.view,
    value: '0',
    label: 'Total Views',
    change: '-',
    isPositive: true,
  ),
  StatData(
    imagePath: AppImages.click,
    value: '0',
    label: 'Total Clicks',
    change: '-',
    isPositive: true,
  ),
  StatData(
    imagePath: AppImages.saves,
    value: '0',
    label: 'Total Shares',
    change: '-',
    isPositive: true,
  ),
  StatData(
    imagePath: AppImages.chats,
    value: '0',
    label: 'Total Chats',
    change: '-',
    isPositive: true,
  ),
  StatData(
    imagePath: AppImages.leads,
    value: '0',
    label: 'Total Leads',
    change: '-',
    isPositive: true,
  ),
  StatData(
    imagePath: AppImages.rate,
    value: '0%',
    label: 'Conv. Rate',
    change: '-',
    isPositive: true,
  ),
];

const List<double> weeklyData = [120, 200, 170, 340, 500, 280, 150];

const List<String> weekDays = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];
