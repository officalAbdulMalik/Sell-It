import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/home/presentation/bloc/home_feed_state.dart';
import 'package:cell_it/features/home/presentation/pages/category_products_screen.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_horizontal_list.dart';
import 'package:cell_it/features/home/presentation/widgets/section_header.dart';
import 'package:cell_it/features/search/presentation/pages/search_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/l10n/app_localizations.dart';
import 'package:cell_it/core/utils/category_l10n_helper.dart';

class FeedContent extends StatelessWidget {
  final HomeFeedLoaded state;
  final Map<String, GlobalKey> categoryKeys;

  const FeedContent({
    super.key,
    required this.state,
    required this.categoryKeys,
  });

  void _goToCategory(
    BuildContext context,
    String name,
    List<FeedItemModel> items,
  ) {
    if (name == 'Recently Viewed' || name == 'Popular Products') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              CategoryProductsScreen(categoryName: name, items: items),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => SearchScreen(initialCategory: name)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEmpty =
        state.recentlyViewed.isEmpty &&
        state.popularProducts.isEmpty &&
        state.knownCategories.isEmpty &&
        state.otherCategories.isEmpty;

    if (isEmpty) {
      return Container(
        height: 200.sp,
        alignment: Alignment.center,
        child: Text(
          state.searchQuery.isNotEmpty
              ? AppLocalizations.of(
                  context,
                )!.noProductsFoundFor(state.searchQuery)
              : AppLocalizations.of(context)!.noProductsAvailable,
          style: AppTextStyles.descriptions.copyWith(
            fontSize: 14.sp,
            color: AppColors.cardLightTextColor,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Recently Viewed
        if (state.recentlyViewed.isNotEmpty) ...[
          SectionHeader(title: AppLocalizations.of(context)!.recentlyViewed),
          SizedBox(height: 10.sp),
          FeedHorizontalList(items: state.recentlyViewed, listId: 'recent'),
          SizedBox(height: 20.sp),
        ],

        // Popular Products
        if (state.popularProducts.isNotEmpty) ...[
          SectionHeader(title: AppLocalizations.of(context)!.popularProducts),
          SizedBox(height: 12.sp),
          FeedHorizontalList(items: state.popularProducts, listId: 'popular'),
          SizedBox(height: 20.sp),
        ],

        // ── Known category sections (Phones, Cars, Electronics …) ──────────
        ..._buildSectionList(
          context,
          state.knownCategories,
          isOther: false,
          keys: categoryKeys,
        ),

        // ── Remaining / "Other" categories at the very end ─────────────────
        if (state.otherCategories.isNotEmpty) ...[
          SectionHeader(
            title: AppLocalizations.of(context)!.otherCategories,
            onSeeAll: () {
              final allOtherItems = state.otherCategories.values
                  .expand((e) => e)
                  .toList();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CategoryProductsScreen(
                    categoryName: AppLocalizations.of(context)!.otherCategories,
                    items: allOtherItems,
                  ),
                ),
              );
            },
          ),
          SizedBox(height: 10.sp),
          FeedHorizontalList(
            items: state.otherCategories.values.expand((e) => e).toList(),
            listId: 'other-categories',
          ),
          SizedBox(height: 20.sp),
        ],
      ],
    );
  }

  /// Builds a list of horizontal-scroll sections from [categories].
  /// [isOther] controls whether to show a heading prefix for each entry.
  List<Widget> _buildSectionList(
    BuildContext context,
    Map<String, List<FeedItemModel>> categories, {
    required bool isOther,
    required Map<String, GlobalKey> keys,
  }) {
    final widgets = <Widget>[];
    for (final entry in categories.entries) {
      final key = keys.putIfAbsent(entry.key, () => GlobalKey());

      // Section label row (tappable → CategoryProductsScreen via See All)
      widgets.add(
        Container(
          key: key,
          child: SectionHeader(
            title: CategoryL10nHelper.getLocalizedCategory(context, entry.key),
            onSeeAll: () => _goToCategory(context, entry.key, entry.value),
          ),
        ),
      );
      widgets.add(SizedBox(height: 10.sp));
      widgets.add(
        FeedHorizontalList(items: entry.value, listId: 'category-${entry.key}'),
      );
      widgets.add(SizedBox(height: 20.sp));
    }
    return widgets;
  }
}
