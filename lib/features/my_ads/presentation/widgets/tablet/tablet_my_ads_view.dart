import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/home/presentation/widgets/home_top_bar.dart';
import 'package:cell_it/features/home/presentation/widgets/tablet_navigation_bar.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/data/repository/my_ads_repository.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_event.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_state.dart';
import 'package:cell_it/features/my_ads/presentation/pages/my_ad_detail_screen.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_card.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ads_empty_view.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ads_filter_tabs.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ads_overview_section.dart';
import 'package:cell_it/features/navigation/presentation/pages/main_navigation_screen.dart';
import 'package:cell_it/features/search/presentation/pages/search_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class TabletMyAdsView extends StatelessWidget {
  final TabController tabController;
  final TextEditingController searchController;
  final TextEditingController tabletGlobalSearchController;
  final ValueChanged<String> onSearchChanged;
  final List<String> tabs;
  final MyAdsState state;
  final List<MyAdModel> filteredAds;
  final MyAdModel? selectedAd;
  final ValueChanged<MyAdModel?> onAdSelected;
  final void Function(int)? onNavigateTab;

  const TabletMyAdsView({
    super.key,
    required this.tabController,
    required this.searchController,
    required this.tabletGlobalSearchController,
    required this.onSearchChanged,
    required this.tabs,
    required this.state,
    required this.filteredAds,
    required this.selectedAd,
    required this.onAdSelected,
    this.onNavigateTab,
  });

  void _navigateToTab(BuildContext context, int index) {
    if (onNavigateTab != null) {
      onNavigateTab!(index);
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
    return Column(
      children: [
        HomeTopBar(onAvatarTap: () => _navigateToTab(context, 4)),
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.sp, 16.sp, 16.sp, 10.sp),
            child: Column(
              children: [
                CustomSearchTextField(
                  imagePath: AppImages.searchIcon,
                  searchController: tabletGlobalSearchController,
                  hintText: context.l10n.searchForProducts,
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
                TabletNavigationBar(
                  activeIndex: 3,
                  onHomeTap: () => _navigateToTab(context, 0),
                  onChatTap: () => _navigateToTab(context, 1),
                  onMyAdsTap: () => _navigateToTab(context, 3),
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
                Expanded(
                  child: selectedAd != null
                      ? _buildSelectedAdView(selectedAd!)
                      : _buildMyAdsListView(context),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedAdView(MyAdModel ad) {
    return BlocProvider(
      key: ValueKey(ad.id),
      create: (context) =>
          MyAdDetailBloc(repository: MyAdsRepository())
            ..add(FetchMyAdDetail(ad.id)),
      child: MyAdDetailScreen(ad: ad, onBackTap: () => onAdSelected(null)),
    );
  }

  Widget _buildMyAdsListView(BuildContext context) {
    final currentTab = tabs[tabController.index];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state is MyAdsLoaded && (state as MyAdsLoaded).overview != null)
            MyAdsOverviewSection(overview: (state as MyAdsLoaded).overview)
          else
            const MyAdsOverviewSection(),
          SizedBox(height: 15.sp),
          MyAdsFilterTabs(
            controller: tabController,
            tabs: tabs,
            isTablet: true,
          ),
          SizedBox(height: 12.sp),
          CustomSearchTextField(
            imagePath: AppImages.searchIcon,
            searchController: searchController,
            hintText: context.l10n.searchAd,
            onChanged: onSearchChanged,
          ),
          SizedBox(height: 12.sp),
          if (state is MyAdsLoading || state is MyAdsInitial)
            const Center(child: CircularProgressIndicator())
          else if (state is MyAdsLoaded) ...[
            if (filteredAds.isEmpty)
              MyAdsEmptyView(tab: currentTab)
            else
              Column(
                children: filteredAds.map((ad) {
                  return MyAdCard(
                    key: ValueKey(ad.id),
                    ad: ad,
                    onTap: () => onAdSelected(ad),
                  );
                }).toList(),
              ),
          ],
          SizedBox(height: 80.sp),
        ],
      ),
    );
  }
}
