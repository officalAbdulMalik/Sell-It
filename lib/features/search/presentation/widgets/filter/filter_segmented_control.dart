import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/localization/app_locale.dart';
import 'package:cell_it/l10n/app_localizations.dart';

/// Display text for the English filter option values ("Any", "This week",
/// "25 km", ...), which stay English because they are mapped to API values.
String filterOptionLabel(AppLocalizations l10n, String option) {
  switch (option) {
    case 'Any':
      return l10n.filterAny;
    case 'New':
      return l10n.filterNew;
    case 'Used':
      return l10n.filterUsed;
    case 'Today':
      return l10n.filterToday;
    case 'This week':
      return l10n.filterThisWeek;
    case 'This month':
      return l10n.filterThisMonth;
    case 'Anywhere':
      return l10n.filterAnywhere;
  }
  final km = RegExp(r'^(\d+) km$').firstMatch(option);
  if (km != null) return l10n.distanceKm(int.parse(km.group(1)!));
  return option;
}

class FilterSegmentedControl extends StatelessWidget {
  final List<String> options;
  final String selectedValue;
  final ValueChanged<String> onChanged;

  const FilterSegmentedControl({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 35.sp,
      alignment: Alignment.centerLeft,
      padding: EdgeInsets.symmetric(horizontal: 27.sp),
      decoration: BoxDecoration(
        color: AppColors.bgColor,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: options.map((option) {
          final isSelected = option == selectedValue;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(option),
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 30.sp,
                alignment: Alignment.center,
                decoration: isSelected
                    ? BoxDecoration(
                        color: AppColors.whiteColor,
                        borderRadius: BorderRadius.circular(8.r),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.blackColor.withValues(alpha: 0.10),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                            spreadRadius: 0,
                          ),
                        ],
                      )
                    : null,
                child: Center(
                  child: Text(
                    filterOptionLabel(context.l10n, option),
                    style: AppTextStyles.bodyMedium17.copyWith(
                      color: isSelected
                          ? AppColors.recentColor
                          : AppColors.color55555C,
                      fontSize: 13.sp,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
