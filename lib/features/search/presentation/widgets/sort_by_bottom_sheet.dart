import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/search/presentation/bloc/search_bloc.dart';
import 'package:cell_it/features/search/presentation/bloc/search_event.dart';

class SortByBottomSheet extends StatelessWidget {
  final String currentSort;

  const SortByBottomSheet({super.key, required this.currentSort});

  static void show(BuildContext context, String currentSort) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.whiteColor,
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
    final List<String> sortOptions = [
      'Newest first',
      'Price: Low to High',
      'Price: High to Low',
      'Nearest to me',
      'Most viewed',
      'Trending',
    ];

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 12.h),
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: AppColors.borderOutlineColor,
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
          SizedBox(height: 16.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.arrow_back,
                    color: AppColors.titleTextColor,
                    size: 24.sp,
                  ),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                SizedBox(width: 16.w),
                Text(
                  'Sort by',
                  style: AppTextStyles.title2.copyWith(
                    color: AppColors.titleTextColor,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: sortOptions.map((option) {
                final isSelected = option == currentSort;
                return InkWell(
                  onTap: () {
                    context.read<SearchBloc>().add(SearchSortChanged(option));
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      vertical: 12.h,
                      horizontal: 16.w,
                    ),
                    margin: EdgeInsets.only(bottom: 8.h),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFF4F6FF)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 20.w,
                          height: 20.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.stepperTextColor
                                  : AppColors.cardLightTextColor,
                              width: isSelected ? 6.w : 1.w,
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Text(
                          option,
                          style: AppTextStyles.title4.copyWith(
                            color: AppColors.titleTextColor,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }
}
