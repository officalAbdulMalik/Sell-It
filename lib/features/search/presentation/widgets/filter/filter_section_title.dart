import 'package:flutter/material.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';

class FilterSectionTitle extends StatelessWidget {
  final String title;

  const FilterSectionTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTextStyles.descriptions2.copyWith(
        color: AppColors.recentSearchTextColor,
        letterSpacing: 0.7,
      ),
    );
  }
}
