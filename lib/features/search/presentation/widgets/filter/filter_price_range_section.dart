import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/search/presentation/widgets/filter/custom_range_slider_shapes.dart';
import 'package:cell_it/features/search/presentation/widgets/filter/filter_section_title.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class FilterPriceRangeSection extends StatelessWidget {
  final RangeValues priceRange;
  final TextEditingController minPriceController;
  final TextEditingController maxPriceController;
  final FocusNode minFocusNode;
  final FocusNode maxFocusNode;
  final ValueChanged<String> onMinPriceChanged;
  final ValueChanged<String> onMaxPriceChanged;
  final ValueChanged<RangeValues> onRangeChanged;

  const FilterPriceRangeSection({
    super.key,
    required this.priceRange,
    required this.minPriceController,
    required this.maxPriceController,
    required this.minFocusNode,
    required this.maxFocusNode,
    required this.onMinPriceChanged,
    required this.onMaxPriceChanged,
    required this.onRangeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FilterSectionTitle(context.l10n.priceRangeSection),
        SizedBox(height: 10.sp),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 44.sp,
                width: double.infinity,
                alignment: Alignment.centerLeft,
                padding: EdgeInsets.symmetric(horizontal: 14.sp),
                decoration: BoxDecoration(
                  color: AppColors.colorF1F1F3,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  children: [
                    Text(
                      context.l10n.minRs,
                      style: AppTextStyles.bodyMedium18.copyWith(
                        fontSize: 14.sp,
                        color: AppColors.recentColor,
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: minPriceController,
                        focusNode: minFocusNode,
                        keyboardType: TextInputType.number,
                        style: AppTextStyles.bodyMedium18.copyWith(
                          fontSize: 14.sp,
                          color: AppColors.recentColor,
                        ),
                        decoration: InputDecoration(
                          hintText: '0',
                          hintStyle: AppTextStyles.bodyMedium18.copyWith(
                            fontSize: 14.sp,
                            color: AppColors.recentColor.withValues(alpha: 0.6),
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: onMinPriceChanged,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 8.sp),
            Expanded(
              child: Container(
                height: 44.sp,
                width: double.infinity,
                alignment: Alignment.centerLeft,
                padding: EdgeInsets.symmetric(horizontal: 14.sp),
                decoration: BoxDecoration(
                  color: AppColors.colorF1F1F3,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  children: [
                    Text(
                      maxPriceController.text.isNotEmpty
                          ? context.l10n.maxRs
                          : context.l10n.maxDash,
                      style: AppTextStyles.bodyMedium18.copyWith(
                        fontSize: 14.sp,
                        color: AppColors.recentColor,
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: maxPriceController,
                        focusNode: maxFocusNode,
                        keyboardType: TextInputType.number,
                        style: AppTextStyles.bodyMedium18.copyWith(
                          fontSize: 14.sp,
                          color: AppColors.recentColor,
                        ),
                        decoration: InputDecoration(
                          hintText: context.l10n.filterAny,
                          hintStyle: AppTextStyles.bodyMedium18.copyWith(
                            fontSize: 14.sp,
                            color: AppColors.recentColor.withValues(alpha: 0.6),
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: onMaxPriceChanged,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.sp),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: const Color(0xFF4C6FFF),
            inactiveTrackColor: const Color(0xFFECECEF),
            thumbColor: AppColors.whiteColor,
            overlayColor: const Color(0xFF4C6FFF).withValues(alpha: 0.15),
            trackHeight: 4.sp,
            rangeTrackShape: CustomRangeSliderTrackShape(thumbRadius: 12.r),
            rangeThumbShape: CustomRangeSliderThumbShape(
              enabledThumbRadius: 12.r,
            ),
            overlayShape: RoundSliderOverlayShape(overlayRadius: 20.r),
            activeTickMarkColor: Colors.transparent,
            inactiveTickMarkColor: Colors.transparent,
          ),
          child: RangeSlider(
            values: priceRange,
            min: 0,
            max: 3000,
            divisions: 30,
            onChanged: onRangeChanged,
          ),
        ),
      ],
    );
  }
}
