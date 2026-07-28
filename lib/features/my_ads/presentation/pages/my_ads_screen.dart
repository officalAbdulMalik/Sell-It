import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/data/repository/my_ads_repository.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_event.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_state.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ads_overview_section.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ads_empty_view.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ads_error_view.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/tab_info_banner.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ads_shimmer_list.dart';

// ────────────────────────────────────────────────────────────────────────────
class MyAdsScreen extends StatefulWidget {
  const MyAdsScreen({super.key});

  @override
  State<MyAdsScreen> createState() => _MyAdsScreenState();
}

class _MyAdsScreenState extends State<MyAdsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<String> _tabs = [
    'All',
    'Active',
    'Pending',
    'Rejected',
    'Inactive',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  static const _inactiveStatuses = {'inactive', 'sold', 'expired', 'paused'};

  List<MyAdModel> _filterAds(List<MyAdModel> ads) {
    final tab = _tabs[_tabController.index].toLowerCase();
    List<MyAdModel> filtered;

    if (tab == 'all') {
      filtered = ads;
    } else if (tab == 'inactive') {
      filtered = ads
          .where((a) => _inactiveStatuses.contains(a.status.toLowerCase()))
          .toList();
    } else {
      filtered = ads.where((a) => a.status.toLowerCase() == tab).toList();
    }

    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where(
            (a) =>
                a.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                a.price.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                a.category.toLowerCase().contains(_searchQuery.toLowerCase()),
          )
          .toList();
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.bgColor,
      body: SafeArea(
        child: BlocBuilder<MyAdsBloc, MyAdsState>(
          builder: (context, state) {
            return CustomScrollView(
              slivers: [
                // ── Header ───────────────────────────────────────────────
                SliverAppBar(
                  backgroundColor: AppColors.whiteColor,
                  surfaceTintColor: Colors.transparent,
                  elevation: 0,
                  pinned: true,
                  titleSpacing: 20.w,
                  toolbarHeight: isLandscape ? 70 : 70.h,
                  title: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Title with total count
                            Builder(
                              builder: (ctx) {
                                final count = state is MyAdsLoaded
                                    ? state.ads.length
                                    : 0;
                                return Text(
                                  'My Ads ($count)',
                                  style: AppTextStyles.title.copyWith(
                                    fontSize: isLandscape ? 16.sp : 20.sp,
                                  ),
                                );
                              },
                            ),
                            SizedBox(height: isLandscape ? 2 : 0),
                            Row(
                              children: [
                                Text(
                                  'Good afternoon',
                                  style: AppTextStyles.descriptions.copyWith(
                                    fontSize: isLandscape ? 10.sp : null,
                                  ),
                                ),
                                SizedBox(width: 4.w),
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

                SliverToBoxAdapter(child: SizedBox(height: 20.h)),

                // ── Overview section ─────────────────────────────────────
                SliverToBoxAdapter(
                  child: Builder(
                    builder: (ctx) {
                      if (state is MyAdsLoaded && state.overview != null) {
                        return MyAdsOverviewSection(overview: state.overview);
                      }
                      return const MyAdsOverviewSection();
                    },
                  ),
                ),

                SliverToBoxAdapter(child: SizedBox(height: 10.h)),

                // ── Filter tabs ──────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Container(
                    height: isLandscape ? 35 : 35.h,
                    decoration: BoxDecoration(
                      color: AppColors.whiteColor,
                      border: Border.all(
                        color: AppColors.whiteColor.withValues(alpha: 0.7),
                        width: 1,
                      ),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      labelPadding: EdgeInsets.symmetric(horizontal: 14.w),
                      indicator: UnderlineTabIndicator(
                        borderSide: BorderSide(
                          color: AppColors.stepperTextColor,
                          width: 2.5,
                        ),
                        insets: EdgeInsets.symmetric(horizontal: -4.w),
                      ),
                      labelColor: AppColors.stepperTextColor,
                      unselectedLabelColor: AppColors.TabColor,
                      labelStyle: AppTextStyles.title1.copyWith(
                        color: AppColors.stepperTextColor,
                        fontSize: isLandscape ? 10.sp : 11.sp,
                      ),
                      unselectedLabelStyle: AppTextStyles.title1.copyWith(
                        color: AppColors.TabColor,
                        fontSize: isLandscape ? 10.sp : 11.sp,
                      ),
                      dividerColor: AppColors.borderOutlineColor,
                      dividerHeight: 1,
                      tabs: _tabs
                          .map(
                            (t) =>
                                Tab(text: t, height: isLandscape ? 36 : 36.h),
                          )
                          .toList(),
                    ),
                  ),
                ),

                SliverToBoxAdapter(child: SizedBox(height: 8.h)),

                // ── Search bar ───────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Container(
                      height: isLandscape ? 44 : 48.h,
                      decoration: BoxDecoration(
                        color: AppColors.whiteColor,
                        borderRadius: BorderRadius.circular(8.r),

                        border: Border.all(
                          color: AppColors.blackColor.withValues(alpha: 0.05),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.titleTextColor.withValues(
                              alpha: 0.04,
                            ),
                            spreadRadius: 0,
                            blurRadius: 2,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (v) => setState(() => _searchQuery = v),
                        style: AppTextStyles.descriptions.copyWith(
                          color: AppColors.titleTextColor,
                          fontSize: isLandscape ? 12.sp : 14.sp,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search Ad',
                          hintStyle: AppTextStyles.descriptions.copyWith(
                            color: AppColors.TextFieldHintColor,
                            fontSize: isLandscape ? 11.sp : 13.sp,
                          ),
                          prefixIcon: Padding(
                            padding: EdgeInsets.all(isLandscape ? 10.0 : 12.0),
                            child: Image.asset(
                              AppImages.searchIcon,
                              height: isLandscape ? 20 : 16.h,
                              width: isLandscape ? 20 : 16.w,
                            ),
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: isLandscape ? 8 : 12.h,
                            horizontal: 4.w,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                SliverToBoxAdapter(child: SizedBox(height: 10.h)),

                // ── Contextual tab banner (Pending / Rejected) ──────────────────
                if (_tabs[_tabController.index] == 'Pending') ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 14.h),
                      child: TabInfoBanner(
                        imagePath: AppImages.accountIcon,
                        message:
                            'Ads are reviewed within 2–6 hours. You\'ll get a notification when approved.',
                        bgColor: AppColors.bannerColor,

                        textColor: AppColors.orangeColor,
                      ),
                    ),
                  ),
                ] else if (_tabs[_tabController.index] == 'Rejected') ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 14.h),
                      child: TabInfoBanner(
                        imagePath: AppImages.ai,
                        message:
                            'Fix the issues below and resubmit. Ads not resubmitted within 30 days will be archived.',
                        bgColor: AppColors.bannerColor1,

                        textColor: AppColors.redColor,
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
                      message: state.message,
                      onRetry: () =>
                          context.read<MyAdsBloc>().add(GetMyAdsRequested()),
                    ),
                  )
                else if (state is MyAdsLoaded) ...[
                  Builder(
                    builder: (ctx) {
                      final filtered = _filterAds(state.ads);
                      if (filtered.isEmpty) {
                        return SliverFillRemaining(
                          hasScrollBody: false,
                          child: MyAdsEmptyView(
                            tab: _tabs[_tabController.index],
                          ),
                        );
                      }
                      return SliverPadding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 4.h,
                        ),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (_, i) => MyAdCard(ad: filtered[i]),
                            childCount: filtered.length,
                          ),
                        ),
                      );
                    },
                  ),
                ],

                SliverToBoxAdapter(child: SizedBox(height: 20.h)),
              ],
            );
          },
        ),
      ),
    );
  }
}
