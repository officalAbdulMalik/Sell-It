import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_event.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_state.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_card.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ads_empty_view.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ads_error_view.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ads_filter_tabs.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ads_overview_section.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ads_search_bar.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ads_shimmer_list.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/tab_info_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class MobileMyAdsView extends StatelessWidget {
  final TabController tabController;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final List<String> tabs;
  final MyAdsState state;
  final List<MyAdModel> filteredAds;
  final String greeting;

  const MobileMyAdsView({
    super.key,
    required this.tabController,
    required this.searchController,
    required this.onSearchChanged,
    required this.tabs,
    required this.state,
    required this.filteredAds,
    this.greeting = "Good Afternoon",
  });

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final currentTab = tabs[tabController.index];

    return CustomScrollView(
      slivers: [
        // ── Header ───────────────────────────────────────────────
        SliverAppBar(
          backgroundColor: AppColors.whiteColor,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          pinned: true,
          titleSpacing: 20.sp,
          toolbarHeight: isLandscape ? 70 : 70.sp,
          title: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      context.l10n.myAdsCount(
                        state is MyAdsLoaded
                            ? (state as MyAdsLoaded).ads.length
                            : 0,
                      ),
                      style: AppTextStyles.title.copyWith(
                        fontSize: isLandscape ? 16.sp : 20.sp,
                      ),
                    ),
                    SizedBox(height: isLandscape ? 2 : 0),
                    Row(
                      children: [
                        Text(
                          '$greeting',
                          style: AppTextStyles.descriptions.copyWith(
                            fontSize: isLandscape ? 10.sp : null,
                          ),
                        ),
                        SizedBox(width: 4.sp),
                        Text(
                          '👋',
                          style: AppTextStyles.descriptions.copyWith(
                            fontSize: isLandscape ? 10.sp : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        SliverToBoxAdapter(child: SizedBox(height: 20.sp)),

        // ── Overview section ─────────────────────────────────────
        SliverToBoxAdapter(
          child: state is MyAdsLoaded && (state as MyAdsLoaded).overview != null
              ? MyAdsOverviewSection(overview: (state as MyAdsLoaded).overview)
              : const MyAdsOverviewSection(),
        ),

        SliverToBoxAdapter(child: SizedBox(height: 15.sp)),

        // ── Filter tabs ──────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.sp),
            child: MyAdsFilterTabs(
              controller: tabController,
              tabs: tabs,
              isLandscape: isLandscape,
            ),
          ),
        ),

        SliverToBoxAdapter(child: SizedBox(height: 18.sp)),

        // ── Search bar ───────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.sp),
            child: MyAdsSearchBar(
              controller: searchController,
              onChanged: onSearchChanged,
              isLandscape: isLandscape,
            ),
          ),
        ),

        SliverToBoxAdapter(child: SizedBox(height: 10.sp)),

        // ── Contextual tab banner (Pending / Rejected) ──────────────────
        if (currentTab == 'Pending' && filteredAds.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.sp, 0, 20.sp, 14.sp),
              child: TabInfoBanner(
                imagePath: AppImages.authinfo,
                imageColor: AppColors.orangeColor,
                message: context.l10n.adsReviewedNotice,
                bgColor: AppColors.bannerColor,
                textColor: AppColors.orangeColor,
              ),
            ),
          ),
        ] else if (currentTab == 'Rejected' && filteredAds.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.sp, 0, 20.sp, 14.sp),
              child: TabInfoBanner(
                imagePath: AppImages.violation,
                message: context.l10n.fixIssuesArchiveNotice,
                bgColor: AppColors.bannerColor1,
                textColor: AppColors.redColor1,
              ),
            ),
          ),
        ],

        // ── Ad list ──────────────────────────────────────────────
        if (state is MyAdsLoading || state is MyAdsInitial)
          const MyAdsShimmerList()
        else if (state is MyAdsFailure)
          SliverFillRemaining(
            hasScrollBody: false,
            child: MyAdsErrorView(
              message: (state as MyAdsFailure).message,
              onRetry: () => context.read<MyAdsBloc>().add(GetMyAdsRequested()),
            ),
          )
        else if (state is MyAdsLoaded) ...[
          if (filteredAds.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: MyAdsEmptyView(tab: currentTab),
            )
          else
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 4.sp),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => MyAdCard(
                    key: ValueKey(filteredAds[i].id),
                    ad: filteredAds[i],
                  ),
                  childCount: filteredAds.length,
                ),
              ),
            ),
        ],

        SliverToBoxAdapter(child: SizedBox(height: 120.sp)),
      ],
    );
  }
}
