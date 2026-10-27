import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/search/presentation/widgets/filter/filter_section_title.dart';
import 'package:cell_it/features/search/presentation/widgets/filter/filter_segmented_control.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class FilterLocationSection extends StatelessWidget {
  final String selectedDistance;
  final ValueChanged<String> onDistanceChanged;
  final String locationText;

  const FilterLocationSection({
    super.key,
    required this.selectedDistance,
    required this.onDistanceChanged,
    this.locationText = 'Peshawar, Pakistan',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FilterSectionTitle(context.l10n.locationSection),
        SizedBox(height: 10.sp),
        Row(
          children: [
            Image.asset(AppImages.locationIcon, width: 15.sp, height: 15.sp),
            SizedBox(width: 2.sp),
            Text(
              locationText,
              style: AppTextStyles.title4.copyWith(fontSize: 12.sp),
            ),
            SizedBox(width: 2.sp),
            Icon(
              Icons.keyboard_arrow_right,
              color: AppColors.stepperTextColor,
              size: 18.sp,
            ),
          ],
        ),
        SizedBox(height: 10.sp),
        FilterSegmentedControl(
          options: const ['5 km', '25 km', '50 km', 'Anywhere'],
          selectedValue: selectedDistance,
          onChanged: onDistanceChanged,
        ),
      ],
    );
  }
}
