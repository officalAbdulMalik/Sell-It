import 'dart:developer';

import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/search/presentation/bloc/search_bloc.dart';
import 'package:cell_it/features/search/presentation/bloc/search_event.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';

class SortByBottomSheet extends StatelessWidget {
  final String currentSort;

  const SortByBottomSheet({super.key, required this.currentSort});

  static void show(BuildContext context, String currentSort) {
    AppBottomSheet.show(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.whiteColor,
      useRootNavigator: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      builder: (_) {
        return BlocProvider.value(
          value: context.read<SearchBloc>(),
          child: SortByBottomSheet(currentSort: currentSort),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, String> sortOptions = {
      'newest': 'Newest first',
      'price_low': 'Price: Low to High',
      'price_high': 'Price: High to Low',
      'nearest': 'Nearest to me',
      'most_viewed': 'Most viewed',
      'trending': 'Trending',
    };

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 5.sp),
          Container(
            width: 36.sp,
            height: 5.sp,
            decoration: BoxDecoration(
              color: AppColors.ScrollColor,
              borderRadius: BorderRadius.circular(100.r),
            ),
          ),
          SizedBox(height: 16.sp),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.sp),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Image.asset(
                    AppImages.arrowleft,
                    width: 24.sp,
                    height: 24.sp,
                  ),
                ),
                SizedBox(width: 9.sp),
                Text('Sort by', style: AppTextStyles.headerText),
              ],
            ),
          ),
          SizedBox(height: 16.sp),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.sp),
            child: Column(
              children: sortOptions.entries.map((entry) {
                final isSelected = entry.key == currentSort;

                return InkWell(
                  onTap: () {
                    context.read<SearchBloc>().add(
                      SearchSortChanged(entry.key),
                    );
                    Navigator.pop(context);
                  },
                  child: Container(
                    height: 40.sp,
                    padding: EdgeInsets.symmetric(
                      vertical: 12.sp,
                      horizontal: 16.sp,
                    ),
                    margin: EdgeInsets.only(bottom: 10.sp),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.stepperTextColor.withValues(alpha: 0.07)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 18.sp,
                          height: 18.sp,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? AppColors.stepperTextColor
                                : Colors.transparent,
                            border: isSelected
                                ? null
                                : Border.all(
                                    color: AppColors.cardLightTextColor
                                        .withValues(alpha: 0.60),
                                    width: 2,
                                  ),
                          ),
                          child: isSelected
                              ? Center(
                                  child: Container(
                                    width: 7.sp,
                                    height: 7.sp,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.whiteColor,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                        SizedBox(width: 11.sp),
                        Text(
                          entry.value,
                          style: AppTextStyles.bodyMedium19.copyWith(
                            color: AppColors.blackTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          SizedBox(height: 24.sp),
        ],
      ),
    );
  }
}
