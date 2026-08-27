import 'package:flutter/material.dart';
import 'package:cell_it/configs/styles/app_layout.dart';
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
  late SearchBloc _searchBloc;

  bool _ignoringListenerChange = false;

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
                padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 8.sp),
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

                    return Row(
                      children: [
                        Expanded(
                          child: CustomSearchTextField(
                            hasShadow: true,
                            height: 47.sp,
                            fillColor: AppColors.whiteColor,
                            imagePath: AppImages.searchIcon,
                            searchController: _searchController,
                            focusNode: _focusNode,
                            autofocus: false,
                            onSubmitted: _onSubmitted,
                            suffixIcon: suffixIcon,
                          ),
                        ),
                        SizedBox(width: 10.sp),
                        GestureDetector(
                          onTap: () async {
                            FocusScope.of(context).unfocus();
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
                            // We no longer need to dispatch the event here because FilterScreen will do it directly.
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
                  child: IntrinsicWidth(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildCategoryItem('Phones', AppImages.phoneicon),
                            _buildCategoryItem('Cars', AppImages.carIcon),
                            _buildCategoryItem(
                              'Buy\nProperty',
                              AppImages.buyproperty,
                            ),
                            _buildCategoryItem('For\nRent', AppImages.forrent),
                            _buildCategoryItem(
                              'Electronics',
                              AppImages.electronics,
                            ),
                            _buildCategoryItem('Bikes', AppImages.bikes),
                            _buildCategoryItem(
                              'Business',
                              AppImages.business,
                              isLast: true,
                            ),
                          ],
                        ),
                        SizedBox(height: 14.sp),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildCategoryItem('Services', AppImages.services),
                            _buildCategoryItem('Pets', AppImages.pets),
                            _buildCategoryItem(
                              'Furniture',
                              AppImages.furniture,
                            ),
                            _buildCategoryItem('Fashion', AppImages.fashion),
                            _buildCategoryItem('Sports', AppImages.sports),
                            _buildCategoryItem('Kids', AppImages.kids),
                            _buildCategoryItem(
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
    String title,
    String imagePath, {
    bool isLast = false,
  }) {
    final categoryName = title.replaceAll('\n', ' ');
    return Padding(
      padding: EdgeInsets.only(right: isLast ? 0 : 12.sp),
      child: GestureDetector(
        onTap: () {
          debugPrint('🔍 [SEARCH CATEGORY SELECTED]: "$categoryName"');
          _searchBloc.add(SearchFilterApplied({'category': categoryName}));
        },
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 50.sp,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                width: 40.sp,
                height: 40.sp,
                decoration: BoxDecoration(
                  color: AppColors.colorWith10Opacity,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                alignment: Alignment.center,
                child: Image.asset(imagePath, height: 19.sp, width: 19.sp),
              ),
              SizedBox(height: 6.sp),
              Container(
                height: 28.sp,
                alignment: Alignment.topCenter,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 9.5.sp,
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
          leading: Image.asset(AppImages.searchIcon, width: 16.sp, height: 16.sp),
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
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 16.sp,
            vertical: isLandscape ? 8 : 10.sp,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: TextSpan(
                  text: '${state.totalResults} ',
                  style: AppTextStyles.bodyMedium21.copyWith(
                    color: AppColors.blackColor,
                    fontSize: isLandscape ? 14 : 15.sp,
                  ),
                  children: [
                    TextSpan(
                      text: 'results',
                      style: AppTextStyles.bodyMedium20.copyWith(
                        color: AppColors.recentSearchTextColor,
                        fontSize: isLandscape ? 12 : 15.sp,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  SortByBottomSheet.show(context, state.sortOption);
                },
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    Text(
                      _getSortDisplayName(state.sortOption),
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
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: EdgeInsets.only(
              left: 16.sp,
              right: 16.sp,
              top: 8.sp,
              bottom: 160.sp,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = 2;
                final spacing = 12.sp;
                final itemWidth = (constraints.maxWidth - spacing) / crossAxisCount;
                
                final itemCount = state.results.length + (state.hasReachedMax ? 0 : 2);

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
                              builder: (_) =>
                                  FeedAdDetailScreen(id: item.id, previewItem: item),
                            ),
                          );
                        },
                      ),
                    );
                  }),
                );
              }
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String query) {
    final hasQuery = query.isNotEmpty;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.sp),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              alignment: Alignment.center,
              height: 76.sp,
              width: 76.sp,
              decoration: BoxDecoration(
                color: AppColors.colorF1F1F3,
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                AppImages.searchnotfound,
                width: 32.sp,
                height: 32.sp,
              ),
            ),
            SizedBox(height: 10.sp),
            Text(
              'No results found',
              style: AppTextStyles.title2.copyWith(
                fontSize: 19.sp,
                color: AppColors.recentColor,
              ),
              textAlign: TextAlign.center,
            ),
            if (hasQuery) ...[
              SizedBox(height: 8.sp),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: AppTextStyles.descriptions,
                  children: [
                    const TextSpan(text: 'No results found for '),
                    TextSpan(
                      text: query,
                      style: AppTextStyles.descriptions.copyWith(
                        color: AppColors.stepperTextColor,
                      ),
                    ),
                    const TextSpan(
                      text:
                          ', try clearing the filters or changing the search term',
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.sp),
              SizedBox(
                width: double.infinity,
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
                    fixedSize: Size(double.infinity, 47.sp),
                    backgroundColor: AppColors.stepperTextColor,
                    foregroundColor: AppColors.whiteColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Filters',
                    style: AppTextStyles.buttonText.copyWith(
                      color: AppColors.whiteColor,
                      fontSize: 15.sp,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10.sp),
              SizedBox(
                width: double.infinity,
                height: 47.sp,
                child: ElevatedButton(
                  onPressed: () {
                    _searchController.clear();
                    _focusNode.requestFocus();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.containercolor,
                    foregroundColor: AppColors.stepperTextColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Search',
                    style: AppTextStyles.buttonText.copyWith(
                      color: AppColors.stepperTextColor,
                      fontSize: 15.sp,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getSortDisplayName(String key) {
    switch (key) {
      case 'newest': return 'Newest first';
      case 'priceLow': return 'Price: Low to High';
      case 'priceHigh': return 'Price: High to Low';
      case 'nearest': return 'Nearest to me';
      case 'mostViewed': return 'Most viewed';
      case 'trending': return 'Trending';
      default: return 'Newest first';
    }
  }
}
