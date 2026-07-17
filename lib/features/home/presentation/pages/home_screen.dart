import 'package:cell_it/features/home/presentation/pages/category_products_screen.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/home/presentation/bloc/home_feed_bloc.dart';
import 'package:cell_it/features/home/presentation/bloc/home_feed_state.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_horizontal_list.dart';
import 'package:cell_it/features/home/presentation/widgets/home_banner_carousel.dart';
import 'package:cell_it/features/home/presentation/widgets/home_categories_section.dart';
import 'package:cell_it/features/home/presentation/widgets/home_location_row.dart';
import 'package:cell_it/features/home/presentation/widgets/home_top_bar.dart';
import 'package:cell_it/features/home/presentation/widgets/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/routes/routes_name.dart';
import 'package:cell_it/features/search/presentation/pages/search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeFeedBloc _bloc;
  final TextEditingController _searchController = TextEditingController();
  final Map<String, GlobalKey> _categoryKeys = {};

  @override
  void initState() {
    super.initState();
    _bloc = HomeFeedBloc()..add(const HomeFeedFetchRequested());
    _searchController.addListener(() {
      _bloc.add(HomeFeedSearchChanged(_searchController.text));
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: const HomeTopBar(),
        body: RefreshIndicator(
          color: AppColors.stepperTextColor,
          onRefresh: () async {
            _bloc.add(const HomeFeedFetchRequested());
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 130.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomSearchTextField(
                  imagePath: AppImages.searchIcon,
                  searchController: _searchController,
                  readOnly: true,
                  onTap: () {
                    Navigator.pushNamed(context, RoutesName.search);
                  },
                ),
                SizedBox(height: 15.h),
                const HomeLocationRow(),
                SizedBox(height: 15.h),
                HomeBannerCarousel(),
                HomeCategoriesSection(
                  onCategoryTapped: (categoryName) {
                    final key = _categoryKeys[categoryName];
                    if (key != null && key.currentContext != null) {
                      Scrollable.ensureVisible(
                        key.currentContext!,
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeInOut,
                        alignment: 0.05,
                      );
                    }
                  },
                ),
                BlocBuilder<HomeFeedBloc, HomeFeedState>(
                  builder: (context, state) {
                    if (state is HomeFeedLoading) {
                      return const _FeedSkeleton();
                    }
                    if (state is HomeFeedError) {
                      return _FeedError(
                        message: state.message,
                        onRetry: () =>
                            _bloc.add(const HomeFeedFetchRequested()),
                      );
                    }
                    if (state is HomeFeedLoaded) {
                      return _FeedContent(
                        state: state,
                        categoryKeys: _categoryKeys,
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Feed content ──────────────────────────────────────────────────────────────

class _FeedContent extends StatelessWidget {
  final HomeFeedLoaded state;
  final Map<String, GlobalKey> categoryKeys;

  const _FeedContent({required this.state, required this.categoryKeys});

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
        MaterialPageRoute(
          builder: (_) => SearchScreen(initialCategory: name),
        ),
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
        height: 200.h,
        alignment: Alignment.center,
        child: Text(
          state.searchQuery.isNotEmpty
              ? 'No products found for "${state.searchQuery}"'
              : 'No products available at the moment',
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
          SectionHeader(
            title: 'Recently Viewed',
            onSeeAll: () =>
                _goToCategory(context, 'Recently Viewed', state.recentlyViewed),
          ),
          SizedBox(height: 12.h),
          FeedHorizontalList(items: state.recentlyViewed),
          SizedBox(height: 20.h),
        ],

        // Popular Products
        if (state.popularProducts.isNotEmpty) ...[
          SectionHeader(
            title: 'Popular Products',
            onSeeAll: () => _goToCategory(
              context,
              'Popular Products',
              state.popularProducts,
            ),
          ),
          SizedBox(height: 12.h),
          FeedHorizontalList(items: state.popularProducts),
          SizedBox(height: 20.h),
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
          Text(
            'Other Categories',
            style: AppTextStyles.title2.copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 16.h),
          ..._buildSectionList(
            context,
            state.otherCategories,
            isOther: true,
            keys: categoryKeys,
          ),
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
            title: entry.key,
            onSeeAll: () => _goToCategory(context, entry.key, entry.value),
          ),
        ),
      );
      widgets.add(SizedBox(height: 10.h));
      widgets.add(FeedHorizontalList(items: entry.value));
      widgets.add(SizedBox(height: 20.h));
    }
    return widgets;
  }
}

// ── Skeleton loader ───────────────────────────────────────────────────────────

class _FeedSkeleton extends StatelessWidget {
  const _FeedSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SkeletonSection(label: 'Recently Viewed'),
        SizedBox(height: 20.h),
        _SkeletonSection(label: 'Popular Products'),
      ],
    );
  }
}

class _SkeletonSection extends StatelessWidget {
  final String label;

  const _SkeletonSection({required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Shimmer(width: 130.w, height: 16.h),
        SizedBox(height: 12.h),
        SizedBox(
          height: 210.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 3,
            separatorBuilder: (_, __) => SizedBox(width: 12.w),
            itemBuilder: (_, __) =>
                _Shimmer(width: 142.w, height: 210.h, radius: 18.r),
          ),
        ),
      ],
    );
  }
}

class _Shimmer extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const _Shimmer({required this.width, required this.height, this.radius = 8});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.borderOutlineColor,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

// ── Error widget ──────────────────────────────────────────────────────────────

class _FeedError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _FeedError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 40.h),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 48.sp,
              color: AppColors.cardLightTextColor,
            ),
            SizedBox(height: 12.h),
            Text(
              'Could not load feed',
              style: AppTextStyles.title2.copyWith(
                color: AppColors.titleTextColor,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.descriptions.copyWith(
                color: AppColors.cardLightTextColor,
                fontSize: 12.sp,
              ),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.stepperTextColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                'Retry',
                style: AppTextStyles.descriptions2.copyWith(
                  color: AppColors.whiteColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
