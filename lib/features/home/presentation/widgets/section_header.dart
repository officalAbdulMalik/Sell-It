import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const SectionHeader({super.key, required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.title2.copyWith(
              fontSize: isTablet ? 14.sp : 16.sp,
            ),
          ),
        ),
        if (onSeeAll != null)
          GestureDetector(
            onTap: onSeeAll,
            child: Text(
              context.l10n.seeAll,
              style: AppTextStyles.title3.copyWith(
                color: AppColors.stepperTextColor,
                fontSize: isTablet ? 12.sp : null,
              ),
            ),
          ),
      ],
    );
  }
}
