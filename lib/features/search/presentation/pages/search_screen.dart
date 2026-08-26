import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/features/search/presentation/bloc/search_bloc.dart';
import 'package:cell_it/features/search/presentation/bloc/search_event.dart';
import 'package:cell_it/features/search/presentation/bloc/search_state.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/core/widgets/universal_product_card.dart';
import 'package:cell_it/features/home/presentation/pages/feed_ad_detail_screen.dart';
import 'package:cell_it/features/search/presentation/widgets/sort_by_bottom_sheet.dart';
import 'package:cell_it/features/search/presentation/widgets/search_shimmer_grid.dart';
import 'package:cell_it/features/search/data/repository/search_repository.dart';
import 'package:cell_it/features/search/presentation/pages/filter_screen.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/utils/category_l10n_helper.dart';
import 'package:cell_it/features/home/presentation/widgets/tablet_navigation_bar.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';
import 'package:cell_it/features/navigation/presentation/pages/main_navigation_screen.dart';

class SearchScreen extends StatefulWidget {
  final String? initialCategory;

  const SearchScreen({super.key, this.initialCategory});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _sortButtonKey = GlobalKey();
  late SearchBloc _searchBloc;

  bool _ignoringListenerChange = false;

  String _getSortLabel(String sortKey) {
    const Map<String, String> sortMap = {
      'newest': 'Newest first',
      'price_low': 'Price: Low to High',
      'price_high': 'Price: High to Low',
      'nearest': 'Nearest to me',
      'most_viewed': 'Most viewed',
      'trending': 'Trending',
    };
    return sortMap[sortKey] ?? sortKey;
  }

  @override
  void initState() {
    super.initState();
    _searchBloc = SearchBloc(repository: SearchRepository());
    if (widget.initialCategory != null) {
      _ignoringListenerChange = true;
      _searchController.text = widget.initialCategory!;
      _searchBloc.add(
        SearchFilterApplied({'category': widget.initialCategory}),
      );
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _focusNode.requestFocus();
        }
      });
    }
    _searchController.addListener(() {
      if (_ignoringListenerChange) {
        _ignoringListenerChange = false;
        return;
      }
      _searchBloc.add(SearchQueryChanged(_searchController.text));
    });
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _searchBloc.add(const LoadMoreSearchResults());
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    _searchBloc.close();
    super.dispose();
  }

  void _onSubmitted(String query) {
    _searchBloc.add(SearchSubmitted(query));
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return BlocProvider.value(
      value: _searchBloc,
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: AppColors.bgColor,
          appBar: AppBar(
            titleSpacing: 0,
            backgroundColor: AppColors.whiteColor,
            elevation: 0,
            leading: IconButton(
              padding: EdgeInsets.only(left: 32.sp),
              icon: Image.asset(
                AppImages.arrowleft,
                width: 24.sp,
                height: 24.sp,
                color: AppColors.titleTextColor,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Padding(
              padding: EdgeInsets.only(left: 10.sp),
              child: Text(
                'Search',
                style: AppTextStyles.labelText1.copyWith(
                  color: AppColors.blackTextColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            centerTitle: false,
          ),
          body: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 20.sp : 16.sp,
                  vertical: 8.sp,
                ),
                child: BlocBuilder<SearchBloc, SearchState>(
                  builder: (context, state) {
                    Widget? suffixIcon;
                    if (_searchController.text.isNotEmpty) {
                      suffixIcon = IconButton(
                        icon: Icon(
                          Icons.close,
                          color: AppColors.titleTextColor,
                          size: isLandscape ? 20 : 20.sp,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          _focusNode.requestFocus();
                        },
                      );
                    }

                    final searchField = CustomSearchTextField(
                      hasShadow: true,
                      height: 47.sp,
                      fillColor: AppColors.whiteColor,
                      imagePath: AppImages.searchIcon,
                      searchController: _searchController,
                      focusNode: _focusNode,
                      autofocus: false,
                      onSubmitted: _onSubmitted,
                      suffixIcon: suffixIcon,
                    );

                    if (isTablet) {
                      return Column(
                        children: [
                          searchField,
                          SizedBox(height: 12.sp),
                          TabletNavigationBar(
                            activeIndex: -1,
                            onHomeTap: () {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const MainNavigationScreen(
                                    initialIndex: 0,
                                  ),
                                ),
                                (route) => false,
                              );
                            },
                            onChatTap: () {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const MainNavigationScreen(
                                    initialIndex: 1,
                                  ),
                                ),
                                (route) => false,
                              );
                            },
                            onMyAdsTap: () {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const MainNavigationScreen(
                                    initialIndex: 3,
                                  ),
                                ),
                                (route) => false,
                              );
                            },
                            onSellTap: () {
                              AuthGate.check(context, () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const CreateListingScreen(),
                                  ),
                                );
                              });
                            },
                          ),
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(child: searchField),
                        SizedBox(width: 10.sp),
                        GestureDetector(
                          onTap: () async {
                            await Navigator.of(
                              context,
                              rootNavigator: true,
                            ).push(
                              MaterialPageRoute(
                                builder: (context) => BlocProvider.value(
                                  value: _searchBloc,
                                  child: const FilterScreen(),
                                ),
                              ),
                            );
                          },
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                height: 44.sp,
                                width: 44.sp,
                                decoration: BoxDecoration(
                                  color: AppColors.stepperTextColor,
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                                alignment: Alignment.center,
                                child: Image.asset(
                                  AppImages.filtericon,
                                  width: 19.sp,
                                  height: 19.sp,
                                ),
                              ),
                              if (context
                                      .read<SearchBloc>()
                                      .activeFiltersCount >
                                  0)
                                Positioned(
                                  right: -4,
                                  top: -4,
                                  child: Container(
                                    height: 18.sp,
                                    width: 18.sp,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: AppColors.whiteColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.filtercontainerBgColor,
                                        width: 2,
                                      ),
                                    ),
                                    child: Text(
                                      '${context.read<SearchBloc>().activeFiltersCount}',
                                      style: AppTextStyles.cardText2.copyWith(
                                        fontSize: 10.sp,
                                        color: AppColors.stepperTextColor,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Expanded(
                child: BlocBuilder<SearchBloc, SearchState>(
                  builder: (context, state) {
                    if (state is SearchInitial) {
                      return _buildInitialState(context, state);
                    } else if (state is SearchSuggestionsLoaded) {
                      if (state.suggestions.isEmpty) {
                        return _buildEmptyState(state.query);
                      }
                      return _buildSuggestionsState(context, state);
                    } else if (state is SearchLoading) {
                      return const SearchShimmerGrid();
                    } else if (state is SearchLoaded) {
                      return _buildResultsState(context, state);
                    } else if (state is SearchEmpty) {
                      return _buildEmptyState(state.query);
                    } else if (state is SearchError) {
                      return Center(
                        child: Text(
                          state.message,
                          style: AppTextStyles.descriptions,
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInitialState(BuildContext context, SearchInitial state) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 20.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state.recentSearches.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'RECENT SEARCH',
                  style: AppTextStyles.descriptions2.copyWith(
                    color: AppColors.recentSearchTextColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                GestureDetector(
                  onTap: () =>
                      context.read<SearchBloc>().add(const SearchClearRecent()),
                  child: Text(
                    'Clear',
                    style: AppTextStyles.bodyMedium17.copyWith(
                      color: AppColors.stepperTextColor,
                      fontSize: 13.sp,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.sp),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.recentSearches.length,
              separatorBuilder: (context, index) =>
                  const Divider(color: AppColors.dividerColor, height: 1),
              itemBuilder: (context, index) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.access_time,
                    color: AppColors.titleTextColor,
                    size: 20.sp,
                  ),
                  title: Text(
                    state.recentSearches[index].query,
                    style: AppTextStyles.bodyMedium18.copyWith(
                      fontSize: 14.sp,
                      color: AppColors.recentColor,
                    ),
                  ),
                  trailing: IconButton(
                    icon: Icon(
                      Icons.close,
                      color: AppColors.blackColor,
                      size: 20.sp,
                    ),
                    onPressed: () {
                      context.read<SearchBloc>().add(
                        DeleteRecentSearch(state.recentSearches[index].id),
                      );
                    },
                  ),

                  onTap: () {
                    _searchController.text = state.recentSearches[index].query;
                    _onSubmitted(state.recentSearches[index].query);
                  },
                );
              },
            ),

            SizedBox(height: 20.sp),
          ],
          Text(
            'BROWSE CATEGORIES',
            style: AppTextStyles.descriptions2.copyWith(
              color: AppColors.recentSearchTextColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 15.sp),
          LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildCategoryItem(
                              context,
                              'Phones',
                              AppImages.phoneicon,
                            ),
                            _buildCategoryItem(
                              context,
                              'Cars',
                              AppImages.carIcon,
                            ),
                            _buildCategoryItem(
                              context,
                              'Buy\nProperty',
                              AppImages.buyproperty,
                            ),
                            _buildCategoryItem(
                              context,
                              'For\nRent',
                              AppImages.forrent,
                            ),
                            _buildCategoryItem(
                              context,
                              'Electronics',
                              AppImages.electronics,
                            ),
                            _buildCategoryItem(
                              context,
                              'Bikes',
                              AppImages.bikes,
                            ),
                            _buildCategoryItem(
                              context,
                              'Business',
                              AppImages.business,
                              isLast: true,
                            ),
                          ],
                        ),
                        SizedBox(
                          height: Responsive.isTablet(context) ? 16.sp : 14.sp,
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildCategoryItem(
                              context,
                              'Services',
                              AppImages.services,
                            ),
                            _buildCategoryItem(context, 'Pets', AppImages.pets),
                            _buildCategoryItem(
                              context,
                              'Furniture',
                              AppImages.furniture,
                            ),
                            _buildCategoryItem(
                              context,
                              'Fashion',
                              AppImages.fashion,
                            ),
                            _buildCategoryItem(
                              context,
                              'Sports',
                              AppImages.sports,
                            ),
                            _buildCategoryItem(context, 'Kids', AppImages.kids),
                            _buildCategoryItem(
                              context,
                              'Other',
                              AppImages.others,
                              isLast: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(
    BuildContext context,
    String title,
    String imagePath, {
    bool isLast = false,
  }) {
    final isTablet = Responsive.isTablet(context);
    final categoryName = title.replaceAll('\n', ' ');
    final itemSpacing = isTablet ? 16.sp : 12.sp;

    return Padding(
      padding: EdgeInsets.only(right: isLast ? 0 : itemSpacing),
      child: GestureDetector(
        onTap: () {
          _searchBloc.add(SearchFilterApplied({'category': categoryName}));
        },
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: isTablet ? 80.sp : 50.sp,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                width: isTablet ? 56.sp : 40.sp,
                height: isTablet ? 56.sp : 40.sp,
                decoration: BoxDecoration(
                  color: AppColors.colorWith10Opacity,
                  borderRadius: BorderRadius.circular(isTablet ? 14.r : 12.r),
                ),
                alignment: Alignment.center,
                child: Image.asset(
                  imagePath,
                  height: isTablet ? 26.sp : 19.sp,
                  width: isTablet ? 26.sp : 19.sp,
                ),
              ),
              SizedBox(height: isTablet ? 8.sp : 6.sp),
              Container(
                height: isTablet ? 32.sp : 28.sp,
                alignment: Alignment.topCenter,
                child: Text(
                  CategoryL10nHelper.getLocalizedCategory(context, title),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: isTablet ? 12.sp : 9.5.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.28,
                    color: const Color(0xFF8B8E97),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionsState(
    BuildContext context,
    SearchSuggestionsLoaded state,
  ) {
    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 8.sp),
      itemCount: state.suggestions.length,
      separatorBuilder: (context, index) =>
          const Divider(color: AppColors.dividerColor, height: 1),
      itemBuilder: (context, index) {
        final suggestion = state.suggestions[index];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Image.asset(
            AppImages.searchIcon,
            width: 16.sp,
            height: 16.sp,
          ),
          title: Text(
            suggestion.title,
            style: AppTextStyles.title4.copyWith(
              fontSize: 16.sp,
              color: AppColors.recentColor,
            ),
          ),
          trailing: Icon(
            Icons.arrow_outward,
            color: AppColors.titleTextColor,
            size: 20.sp,
          ),
          onTap: () {
            _searchController.text = suggestion.title;
            _onSubmitted(suggestion.title);
          },
        );
      },
    );
  }

  Widget _buildResultsState(BuildContext context, SearchLoaded state) {
    final isTablet = Responsive.isTablet(context);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? 20.sp : 16.sp,
            vertical: isLandscape ? 8 : (isTablet ? 12.sp : 10.sp),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              RichText(
                text: TextSpan(
                  text: '${state.results.length} ',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    color: AppColors.blackColor,
                    fontSize: isTablet ? 18.sp : 15.sp,
                    fontWeight: FontWeight.w800,
                  ),
                  children: [
                    TextSpan(
                      text: 'results',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        color: const Color(0xFF94A3B8),
                        fontSize: isTablet ? 18.sp : 15.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (isTablet) ...[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        await Navigator.of(context, rootNavigator: true).push(
                          MaterialPageRoute(
                            builder: (context) => BlocProvider.value(
                              value: _searchBloc,
                              child: const FilterScreen(),
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.sp,
                          vertical: 8.sp,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.stepperTextColor,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              AppImages.filtericon,
                              color: Colors.white,
                              width: 16.sp,
                              height: 16.sp,
                            ),
                            SizedBox(width: 6.sp),
                            Text(
                              'Filters',
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13.sp,
                              ),
                            ),
                            if (context.read<SearchBloc>().activeFiltersCount >
                                0) ...[
                              SizedBox(width: 6.sp),
                              Container(
                                width: 18.sp,
                                height: 18.sp,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '${context.read<SearchBloc>().activeFiltersCount}',
                                  style: TextStyle(
                                    fontFamily: 'PlusJakartaSans',
                                    color: AppColors.stepperTextColor,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 10.sp,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 10.sp),
                    GestureDetector(
                      key: _sortButtonKey,
                      onTap: () {
                        SortByBottomSheet.show(
                          context,
                          state.sortOption,
                          anchorKey: _sortButtonKey,
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.sp,
                          vertical: 8.sp,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Sort: ',
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                color: const Color(0xFF64748B),
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              _getSortLabel(state.sortOption),
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                color: const Color(0xFF1E293B),
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(width: 4.sp),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: const Color(0xFF1E293B),
                              size: 16.sp,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                GestureDetector(
                  onTap: () {
                    SortByBottomSheet.show(context, state.sortOption);
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    children: [
                      Text(
                        _getSortLabel(state.sortOption),
                        style: AppTextStyles.title4.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppColors.recentColor,
                          fontSize: isLandscape ? 14 : null,
                        ),
                      ),
                      SizedBox(width: 4.sp),
                      Icon(
                        Icons.keyboard_arrow_down,
                        color: AppColors.blackColor,
                        size: isLandscape ? 20 : 14.sp,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: EdgeInsets.only(
              left: isTablet ? 20.sp : 16.sp,
              right: isTablet ? 20.sp : 16.sp,
              top: 8.sp,
              bottom: 160.sp,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = isTablet ? 3 : 2;
                final spacing = isTablet ? 14.sp : 12.sp;
                final itemWidth =
                    (constraints.maxWidth - spacing * (crossAxisCount - 1)) /
                    crossAxisCount;

                final itemCount =
                    state.results.length + (state.hasReachedMax ? 0 : 2);

                return Wrap(
                  spacing: spacing,
                  runSpacing: 12.sp,
                  children: List.generate(itemCount, (index) {
                    if (index >= state.results.length) {
                      return SizedBox(
                        width: itemWidth,
                        child: const SearchCardShimmer(),
                      );
                    }
                    final item = state.results[index];
                    return SizedBox(
                      width: itemWidth,
                      child: UniversalProductCard(
                        id: item.id,
                        title: item.displayTitle,
                        price: item.displayPrice,
                        location: item.location,
                        timeAgo: item.timeAgo,
                        tag: item.aiAnalysis.detectedCondition,
                        imageUrl: item.firstImage,
                        videoUrl: item.videoUrl,
                        rawItem: item,
                        onTap: () {
                          Navigator.of(context, rootNavigator: true).push(
                            MaterialPageRoute(
                              builder: (_) => FeedAdDetailScreen(
                                id: item.id,
                                previewItem: item,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String query) {
    final isTablet = Responsive.isTablet(context);
    final hasQuery = query.isNotEmpty;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 32.sp : 16.sp,
          vertical: 24.sp,
        ),
        child: SizedBox(
          width: isTablet ? 380.sp : double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                alignment: Alignment.center,
                height: isTablet ? 84.sp : 76.sp,
                width: isTablet ? 84.sp : 76.sp,
                decoration: const BoxDecoration(
                  color: Color(0xFFF1F5F9),
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  AppImages.searchnotfound,
                  width: isTablet ? 36.sp : 32.sp,
                  height: isTablet ? 36.sp : 32.sp,
                ),
              ),
              SizedBox(height: isTablet ? 16.sp : 12.sp),
              Text(
                'No results found',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: isTablet ? 20.sp : 18.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
                textAlign: TextAlign.center,
              ),
              if (hasQuery) ...[
                SizedBox(height: 8.sp),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: isTablet ? 14.sp : 13.sp,
                      color: const Color(0xFF64748B),
                      height: 1.4,
                    ),
                    children: [
                      const TextSpan(text: 'No results found for '),
                      TextSpan(
                        text: query,
                        style: TextStyle(
                          color: AppColors.stepperTextColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const TextSpan(
                        text:
                            ', try clearing the filters or changing the search term',
                      ),
                    ],
                  ),
                ),
              ],
              SizedBox(height: isTablet ? 20.sp : 16.sp),
              SizedBox(
                width: double.infinity,
                height: isTablet ? 48.sp : 46.sp,
                child: ElevatedButton(
                  onPressed: () async {
                    await Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute(
                        builder: (context) => BlocProvider.value(
                          value: _searchBloc,
                          child: const FilterScreen(),
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.stepperTextColor,
                    foregroundColor: AppColors.whiteColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Filters',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      color: AppColors.whiteColor,
                      fontSize: isTablet ? 15.sp : 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10.sp),
              SizedBox(
                width: double.infinity,
                height: isTablet ? 48.sp : 46.sp,
                child: ElevatedButton(
                  onPressed: () {
                    _searchController.clear();
                    _focusNode.requestFocus();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDCEAFE),
                    foregroundColor: AppColors.stepperTextColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Search',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      color: AppColors.stepperTextColor,
                      fontSize: isTablet ? 15.sp : 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
