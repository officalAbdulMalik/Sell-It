import 'dart:async';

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
import 'package:cell_it/features/navigation/presentation/pages/main_navigation_screen.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/search/presentation/pages/search_screen.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_content.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_skeleton.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_error.dart';



class HomeScreen extends StatefulWidget {
  final void Function(int)? onNavigateTab;

  const HomeScreen({super.key, this.onNavigateTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  late final HomeFeedBloc _bloc;
  final TextEditingController _searchController = TextEditingController();
  final Map<String, GlobalKey> _categoryKeys = {};

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _bloc = HomeFeedBloc()..add(const HomeFeedFetchRequested());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _bloc.close();
    super.dispose();
  }

  void _navigateToTab(int index) {
    if (widget.onNavigateTab != null) {
      widget.onNavigateTab!(index);
    } else {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => MainNavigationScreen(initialIndex: index),
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: HomeTopBar(
          onAvatarTap: () => _navigateToTab(4),
        ),
        body: RefreshIndicator(
          color: AppColors.stepperTextColor,
          onRefresh: () {
            final completer = Completer<void>();
            _bloc.add(HomeFeedFetchRequested(completer: completer));
            return completer.future;
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              Responsive.isTablet(context) ? 20.sp : 16.sp,
              Responsive.isTablet(context) ? 12.sp : 17.sp,
              Responsive.isTablet(context) ? 20.sp : 16.sp,
              160.sp,
            ),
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
                SizedBox(height: 15.sp),
                if (Responsive.isTablet(context)) ...[
                  TabletNavigationBar(
                    onHomeTap: () => _navigateToTab(0),
                    onChatTap: () => _navigateToTab(1),
                    onMyAdsTap: () => _navigateToTab(3),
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
                  SizedBox(height: 15.sp),
                ] else ...[
                  const HomeLocationRow(),
                  SizedBox(height: 15.sp),
                ],
                HomeBannerCarousel(),
                HomeCategoriesSection(
                  onCategoryTapped: (categoryName) {
                    debugPrint('📱 [HOME CATEGORY TAPPED]: "$categoryName"');
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            SearchScreen(initialCategory: categoryName),
                      ),
                    );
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
