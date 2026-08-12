import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';

import 'package:cell_it/features/home/presentation/bloc/home_feed_bloc.dart';
import 'package:cell_it/features/home/presentation/bloc/home_feed_state.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/home/presentation/widgets/home_banner_carousel.dart';
import 'package:cell_it/features/home/presentation/widgets/home_categories_section.dart';
import 'package:cell_it/features/home/presentation/widgets/home_location_row.dart';
import 'package:cell_it/features/home/presentation/widgets/home_top_bar.dart';
import 'package:cell_it/features/home/presentation/widgets/tablet_navigation_bar.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/search/presentation/pages/search_screen.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_content.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_skeleton.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_error.dart';

import 'package:cell_it/features/home/presentation/pages/category_products_screen.dart';

class HomeScreen extends StatefulWidget {
  final void Function(int)? onNavigateTab;

  const HomeScreen({super.key, this.onNavigateTab});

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
            padding: Responsive.isTablet(context)
                ? EdgeInsets.fromLTRB(33.w, 17.h, 34.w, 130.h)
                : EdgeInsets.fromLTRB(16.w, 17.h, 16.w, 130.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomSearchTextField(
                  imagePath: AppImages.searchIcon,
                  searchController: _searchController,
                  readOnly: true,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const SearchScreen(),
                      ),
                    );
                  },
                ),
                SizedBox(height: 15.h),
                if (Responsive.isTablet(context)) ...[
                  TabletNavigationBar(
                    onHomeTap: () => widget.onNavigateTab?.call(0),
                    onChatTap: () => widget.onNavigateTab?.call(1),
                    onMyAdsTap: () => widget.onNavigateTab?.call(3),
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
                  SizedBox(height: 15.h),
                ],
                if (!Responsive.isTablet(context)) ...[
                  const HomeLocationRow(),
                  SizedBox(height: 15.h),
                ],
                HomeBannerCarousel(),
                HomeCategoriesSection(
                  onCategoryTapped: (categoryName) {
                    final state = _bloc.state;
                    if (state is HomeFeedLoaded) {
                      final items =
                          state.knownCategories[categoryName] ??
                          state.otherCategories[categoryName] ??
                          [];

                      if (items.isNotEmpty) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                SearchScreen(initialCategory: categoryName),
                          ),
                        );
                      }
                    }
                  },
                ),

                BlocBuilder<HomeFeedBloc, HomeFeedState>(
                  builder: (context, state) {
                    if (state is HomeFeedLoading) {
                      return const FeedSkeleton();
                    }
                    if (state is HomeFeedError) {
                      return FeedError(
                        message: state.message,
                        onRetry: () =>
                            _bloc.add(const HomeFeedFetchRequested()),
                      );
                    }
                    if (state is HomeFeedLoaded) {
                      return FeedContent(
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
