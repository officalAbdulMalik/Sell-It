import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/search/presentation/bloc/search_bloc.dart';
import 'package:cell_it/features/search/presentation/bloc/search_event.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/l10n/app_localizations.dart';
import 'package:cell_it/core/localization/app_locale.dart';

/// Display text for a sort key (both `price_low` and `priceLow` spellings).
String sortOptionLabel(AppLocalizations l10n, String key) {
  switch (key) {
    case 'price_low':
    case 'priceLow':
      return l10n.sortPriceLow;
    case 'price_high':
    case 'priceHigh':
      return l10n.sortPriceHigh;
    case 'nearest':
      return l10n.sortNearest;
    case 'most_viewed':
    case 'mostViewed':
      return l10n.sortMostViewed;
    case 'trending':
      return l10n.sortTrending;
    default:
      return l10n.sortNewest;
  }
}

class SortByBottomSheet extends StatelessWidget {
  final String currentSort;

  const SortByBottomSheet({super.key, required this.currentSort});

  static const Map<String, String> sortOptions = {
    'newest': 'Newest first',
    'price_low': 'Price: Low to High',
    'price_high': 'Price: High to Low',
    'nearest': 'Nearest to me',
    'most_viewed': 'Most viewed',
    'trending': 'Trending',
  };

  static void show(
    BuildContext context,
    String currentSort, {
    GlobalKey? anchorKey,
  }) {
    final isTablet = Responsive.isTablet(context);
    final searchBloc = context.read<SearchBloc>();

    if (isTablet) {
      Offset offset = Offset.zero;
      Size size = Size.zero;
      if (anchorKey?.currentContext != null) {
        final renderBox =
            anchorKey!.currentContext!.findRenderObject() as RenderBox?;
        if (renderBox != null) {
          offset = renderBox.localToGlobal(Offset.zero);
          size = renderBox.size;
        }
      }

      final screenSize = MediaQuery.of(context).size;
      final double top = offset.dy > 0
          ? (offset.dy + size.height + 6.0)
          : 130.0;
      final double right = offset.dx > 0
          ? (screenSize.width - (offset.dx + size.width))
          : 20.0;

      showDialog(
        context: context,
        barrierColor: Colors.black.withValues(alpha: 0.05),
        barrierDismissible: true,
        useRootNavigator: true,
        builder: (dialogContext) {
          return BlocProvider.value(
            value: searchBloc,
            child: Stack(
              children: [
                Positioned(
                  top: top,
                  right: right.clamp(16.0, screenSize.width - 240.0),
                  child: Material(
                    color: Colors.transparent,
                    child: _TabletSortPopover(currentSort: currentSort),
                  ),
                ),
              ],
            ),
          );
        },
      );
      return;
    }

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
          value: searchBloc,
          child: SortByBottomSheet(currentSort: currentSort),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, String> sortOptions = {
      for (final key in const [
        'newest',
        'priceLow',
        'priceHigh',
        'nearest',
        'mostViewed',
        'trending',
      ])
        key: sortOptionLabel(context.l10n, key),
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
                    matchTextDirection: true,
                    width: 24.sp,
                    height: 24.sp,
                  ),
                ),
                SizedBox(width: 9.sp),
                Text(context.l10n.sortBy, style: AppTextStyles.headerText),
              ],
            ),
          ),
          SizedBox(height: 16.sp),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.sp),
            child: Column(
              children: sortOptions.entries.map((entry) {
                final isSelected =
                    entry.key == currentSort || entry.value == currentSort;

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

class _TabletSortPopover extends StatelessWidget {
  final String currentSort;

  const _TabletSortPopover({required this.currentSort});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220.sp,
      padding: EdgeInsets.symmetric(horizontal: 8.sp, vertical: 8.sp),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: SortByBottomSheet.sortOptions.entries.map((entry) {
          final isSelected =
              entry.key == currentSort || entry.value == currentSort;

          return InkWell(
            onTap: () {
              context.read<SearchBloc>().add(SearchSortChanged(entry.key));
              Navigator.pop(context);
            },
            borderRadius: BorderRadius.circular(10.r),
            child: Container(
              height: 42.sp,
              padding: EdgeInsets.symmetric(horizontal: 12.sp),
              margin: EdgeInsets.symmetric(vertical: 2.sp),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFF1F5FD)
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
                          ? const Color(0xFF386BF6)
                          : Colors.transparent,
                      border: isSelected
                          ? null
                          : Border.all(
                              color: const Color(0xFFCBD5E1),
                              width: 1.5,
                            ),
                    ),
                    child: isSelected
                        ? Center(
                            child: Container(
                              width: 7.sp,
                              height: 7.sp,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                              ),
                            ),
                          )
                        : null,
                  ),
                  SizedBox(width: 10.sp),
                  Expanded(
                    child: Text(
                      entry.value,
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        color: isSelected
                            ? const Color(0xFF1E293B)
                            : const Color(0xFF334155),
                        fontSize: 13.sp,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
