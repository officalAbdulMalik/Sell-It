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
import 'package:cell_it/features/home/presentation/widgets/feed_product_card.dart';
import 'package:cell_it/features/search/presentation/widgets/sort_by_bottom_sheet.dart';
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

  @override
  void initState() {
    super.initState();
    _searchBloc = SearchBloc(repository: SearchRepository());
    if (widget.initialCategory != null) {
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
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    return BlocProvider.value(
      value: _searchBloc,
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: AppColors.bgColor,
        appBar: AppBar(
          backgroundColor: AppColors.bgColor,
          elevation: 0,
          leading: IconButton(
            icon: Image.asset(
              AppImages.arrowleft,
              width: 24.w,
              height: 24.h,
              color: AppColors.titleTextColor,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'Search',
            style: AppTextStyles.title2.copyWith(
              color: AppColors.titleTextColor,
            ),
          ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: BlocBuilder<SearchBloc, SearchState>(
                builder: (context, state) {
                  Widget? suffixIcon;
                  List<Widget> suffixActions = [];

                  if (_searchController.text.isNotEmpty) {
                    suffixActions.add(
                      IconButton(
                        icon: Icon(
                          Icons.close,
                          color: AppColors.titleTextColor,
                          size: isLandscape ? 20 : 20.sp,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          _focusNode.requestFocus();
                        },
                      ),
                    );
                  }

                  suffixActions.add(
                    Padding(
                      padding: EdgeInsets.only(
                        right: isLandscape ? 8 : 8.w,
                        left: suffixActions.isNotEmpty ? 0 : (isLandscape ? 8 : 8.w),
                      ),
                      child: GestureDetector(
                        onTap: () async {
                          await Navigator.of(context, rootNavigator: true).push(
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
                              padding: EdgeInsets.all(isLandscape ? 8 : 8.w),
                              decoration: BoxDecoration(
                                color: AppColors.stepperTextColor,
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                                child: Icon(
                                  Icons.tune,
                                  color: AppColors.whiteColor,
                                  size: isLandscape ? 16 : 16.sp,
                                ),
                            ),
                            if (context.read<SearchBloc>().activeFiltersCount >
                                0)
                              Positioned(
                                right: -4,
                                top: -4,
                                child: Container(
                                  padding: EdgeInsets.all(isLandscape ? 4 : 4.w),
                                  decoration: const BoxDecoration(
                                    color: AppColors.whiteColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${context.read<SearchBloc>().activeFiltersCount}',
                                      style: TextStyle(
                                        color: AppColors.stepperTextColor,
                                        fontSize: isLandscape ? 8 : 8.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );

                  if (suffixActions.isNotEmpty) {
                    suffixIcon = Row(
                      mainAxisSize: MainAxisSize.min,
                      children: suffixActions,
                    );
                  }

                  return CustomSearchTextField(
                    imagePath: AppImages.searchIcon,
                    searchController: _searchController,
                    focusNode: _focusNode,
                    autofocus: false,
                    onSubmitted: _onSubmitted,
                    suffixIcon: suffixIcon,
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
                    return _buildSuggestionsState(context, state);
                  } else if (state is SearchLoading) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: AppColors.stepperTextColor,
                      ),
                    );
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
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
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
                    color: AppColors.cardLightTextColor,
                  ),
                ),
                GestureDetector(
                  onTap: () =>
                      context.read<SearchBloc>().add(const SearchClearRecent()),
                  child: Text(
                    'Clear',
                    style: AppTextStyles.buttonText2.copyWith(
                      color: AppColors.stepperTextColor,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.recentSearches.length,
              separatorBuilder: (context, index) =>
                  const Divider(color: AppColors.borderOutlineColor, height: 1),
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
                    style: AppTextStyles.title4,
                  ),
                  trailing: IconButton(
                    icon: Icon(
                      Icons.close,
                      color: AppColors.titleTextColor,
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
            SizedBox(height: 24.h),
          ],
          Text(
            'BROWSE CATEGORIES',
            style: AppTextStyles.descriptions2.copyWith(
              color: AppColors.cardLightTextColor,
            ),
          ),
          SizedBox(height: 16.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(22.r),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.whiteColor,
                  blurRadius: 24,
                  spreadRadius: 0,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: constraints.maxWidth,
                    ),
                    child: IntrinsicWidth(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildCategoryItem('Phones', AppImages.phoneicon),
                              _buildCategoryItem('Cars', AppImages.carIcon),
                              _buildCategoryItem(
                                'Buy\nProperty',
                                AppImages.buyproperty,
                              ),
                              _buildCategoryItem('For\nRent', AppImages.forrent),
                              _buildCategoryItem('Electronics', AppImages.electronics),
                              _buildCategoryItem('Bikes', AppImages.bikes),
                              _buildCategoryItem('Business', AppImages.business, isLast: true),
                            ],
                          ),
                          SizedBox(height: 14.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildCategoryItem('Services', AppImages.services),
                              _buildCategoryItem('Pets', AppImages.pets),
                              _buildCategoryItem('Furniture', AppImages.furniture),
                              _buildCategoryItem('Fashion', AppImages.fashion),
                              _buildCategoryItem('Sports', AppImages.sports),
                              _buildCategoryItem('Kids', AppImages.kids),
                              _buildCategoryItem('Other', AppImages.others, isLast: true),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(String title, String imagePath, {bool isLast = false}) {
    final categoryName = title.replaceAll('\n', ' ');
    return Padding(
      padding: EdgeInsets.only(right: isLast ? 0 : 12.w),
      child: GestureDetector(
        onTap: () {
          context.read<SearchBloc>().add(
            SearchFilterApplied({'category': categoryName}),
          );
        },
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 50.w,
          child: Column(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: AppColors.colorWith10Opacity,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                alignment: Alignment.center,
                child: Image.asset(imagePath, height: 19.h, width: 19.w),
              ),
              SizedBox(height: 6.h),
              Text(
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
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      itemCount: state.suggestions.length,
      separatorBuilder: (context, index) =>
          const Divider(color: AppColors.borderOutlineColor, height: 1),
      itemBuilder: (context, index) {
        final suggestion = state.suggestions[index];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Image.asset(
            AppImages.searchIcon,
            width: 20.w,
            height: 20.w,
            color: AppColors.titleTextColor,
          ),
          title: Text(suggestion.title, style: AppTextStyles.title4),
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
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: isLandscape ? 8 : 12.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: TextSpan(
                  text: '${state.results.length} ',
                  style: AppTextStyles.title4.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: isLandscape ? 14 : null,
                  ),
                  children: [
                    TextSpan(
                      text: 'results',
                      style: AppTextStyles.descriptions.copyWith(
                        color: AppColors.cardLightTextColor,
                        fontSize: isLandscape ? 12 : null,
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
                      state.sortOption,
                      style: AppTextStyles.title4.copyWith(
                        fontWeight: FontWeight.w500,
                        fontSize: isLandscape ? 14 : null,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: AppColors.titleTextColor,
                      size: isLandscape ? 20 : 20.sp,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            controller: _scrollController,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 16.h,
              childAspectRatio: 0.7,
            ),
            itemCount:
                state.results.length +
                (state.hasReachedMax ? 0 : 2), // Add mock spaces for loading
            itemBuilder: (context, index) {
              if (index >= state.results.length) {
                return const Center(child: CircularProgressIndicator());
              }
              return FeedProductCard(item: state.results[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String query) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(AppImages.notfound, width: 120.w, height: 120.w),
          SizedBox(height: 16.h),
          Text(
            query.isEmpty
                ? 'No results found'
                : 'No results found for "$query"',
            style: AppTextStyles.title2,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            'Try checking your spelling or use more general terms',
            textAlign: TextAlign.center,
            style: AppTextStyles.descriptions,
          ),
        ],
      ),
    );
  }
}
