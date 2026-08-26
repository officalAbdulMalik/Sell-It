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
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/features/home/presentation/widgets/home_top_bar.dart';
import 'package:cell_it/features/home/presentation/widgets/tablet_navigation_bar.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/search/presentation/pages/search_screen.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_event.dart';
import 'package:cell_it/features/my_ads/presentation/pages/my_ad_detail_screen.dart';
import 'package:cell_it/features/navigation/presentation/pages/main_navigation_screen.dart';

// ────────────────────────────────────────────────────────────────────────────
class MyAdsScreen extends StatefulWidget {
  final void Function(int index)? onNavigateTab;

  const MyAdsScreen({super.key, this.onNavigateTab});

  @override
  State<MyAdsScreen> createState() => _MyAdsScreenState();
}

class _MyAdsScreenState extends State<MyAdsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _tabletGlobalSearchController = TextEditingController();
  String _searchQuery = '';
  MyAdModel? _selectedAd;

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
    _tabletGlobalSearchController.dispose();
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

  Widget _buildTabletLayout(BuildContext context) {
    return Column(
      children: [
        HomeTopBar(
          onAvatarTap: () => _navigateToTab(4),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.sp, 16.sp, 16.sp, 10.sp),
            child: Column(
              children: [
                CustomSearchTextField(
                  imagePath: AppImages.searchIcon,
                  searchController: _tabletGlobalSearchController,
                  hintText: 'Search for products',
                  readOnly: true,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (context) => const SearchScreen()),
                    );
                  },
                ),
                SizedBox(height: 15.sp),
                TabletNavigationBar(
                  activeIndex: 3,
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
                Expanded(
                  child: BlocBuilder<MyAdsBloc, MyAdsState>(
                    builder: (context, state) {
                      if (_selectedAd != null) {
                        return _buildSelectedAdTabletView(_selectedAd!);
                      }
                      return _buildMyAdsListTabletView(state);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedAdTabletView(MyAdModel ad) {
    return BlocProvider(
      key: ValueKey(ad.id),
      create: (context) => MyAdDetailBloc(repository: MyAdsRepository())
        ..add(FetchMyAdDetail(ad.id)),
      child: MyAdDetailScreen(
        ad: ad,
        onBackTap: () {
          setState(() {
            _selectedAd = null;
          });
        },
      ),
    );
  }

  Widget _buildMyAdsListTabletView(MyAdsState state) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state is MyAdsLoaded && state.overview != null)
            MyAdsOverviewSection(overview: state.overview)
          else
            const MyAdsOverviewSection(),
          SizedBox(height: 15.sp),
          Container(
            height: 44.sp,
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              padding: EdgeInsets.symmetric(horizontal: 16.sp),
              labelPadding: EdgeInsets.symmetric(horizontal: 16.sp),
              indicator: UnderlineTabIndicator(
                borderSide: BorderSide(
                  color: AppColors.stepperTextColor,
                  width: 3.sp,
                ),
                insets: EdgeInsets.symmetric(horizontal: -4.sp),
              ),
              labelColor: AppColors.stepperTextColor,
              unselectedLabelColor: AppColors.TabColor,
              labelStyle: AppTextStyles.title1.copyWith(
                color: AppColors.stepperTextColor,
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelStyle: AppTextStyles.title1.copyWith(
                color: AppColors.TabColor,
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
              ),
              dividerColor: Colors.transparent,
              dividerHeight: 0,
              tabs: _tabs.map((t) => Tab(text: t, height: 44.sp)).toList(),
            ),
          ),
          SizedBox(height: 12.sp),
          CustomSearchTextField(
            imagePath: AppImages.searchIcon,
            searchController: _searchController,
            hintText: 'Search Ad',
            onChanged: (v) => setState(() => _searchQuery = v),
          ),
          SizedBox(height: 12.sp),
          if (state is MyAdsLoading || state is MyAdsInitial)
            const Center(child: CircularProgressIndicator())
          else if (state is MyAdsLoaded) ...[
            Builder(
              builder: (ctx) {
                final filtered = _filterAds(state.ads);
                if (filtered.isEmpty) {
                  return MyAdsEmptyView(tab: _tabs[_tabController.index]);
                }
                return Column(
                  children: filtered.map((ad) {
                    return MyAdCard(
                      ad: ad,
                      onTap: () {
                        setState(() {
                          _selectedAd = ad;
                        });
                      },
                    );
                  }).toList(),
                );
              },
            ),
          ],
          SizedBox(height: 80.sp),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final isTablet = Responsive.isTablet(context);

    if (isTablet) {
      return Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: AppColors.bgColor,
        body: SafeArea(
          child: _buildTabletLayout(context),
        ),
      );
    }

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.bgColor,
      appBar: null,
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

                SliverToBoxAdapter(
                  child: SizedBox(height: 20.sp),
                ),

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

                SliverToBoxAdapter(
                  child: SizedBox(height: 15.sp),
                ),

                // ── Filter tabs ──────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.sp,
                    ),
                    child: Container(
                      height: isLandscape ? 35 : 35.sp,
                      decoration: BoxDecoration(
                        color: AppColors.whiteColor,
                        borderRadius: BorderRadius.zero,
                        border: Border.all(
                          color: AppColors.whiteColor.withValues(
                            alpha: 0.7,
                          ),
                          width: 1,
                        ),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        isScrollable: true,
                        tabAlignment: TabAlignment.start,
                        padding: EdgeInsets.symmetric(horizontal: 16.sp),
                        labelPadding: EdgeInsets.symmetric(horizontal: 14.sp),
                        indicator: UnderlineTabIndicator(
                          borderSide: BorderSide(
                            color: AppColors.stepperTextColor,
                            width: 2.5,
                          ),
                          insets: EdgeInsets.symmetric(horizontal: -4.sp),
                        ),
                        labelColor: AppColors.stepperTextColor,
                        unselectedLabelColor: AppColors.TabColor,
                        labelStyle: AppTextStyles.title1.copyWith(
                          color: AppColors.stepperTextColor,
                          fontSize: 11.sp,
                        ),
                        unselectedLabelStyle: AppTextStyles.title1.copyWith(
                          color: AppColors.TabColor,
                          fontSize: 11.sp,
                        ),
                        dividerColor: AppColors.borderOutlineColor,
                        dividerHeight: 1,
                        tabs: _tabs
                            .map(
                              (t) =>
                                  Tab(text: t, height: isLandscape ? 36 : 36.sp),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 18.sp,
                  ),
                ),

                // ── Search bar ───────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.sp),
                    child: Container(
                      height: isLandscape ? 44 : 44.sp,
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
                              height: isLandscape ? 20 : 16.sp,
                              width: isLandscape ? 20 : 16.sp,
                            ),
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: isLandscape ? 8 : 12.sp,
                            horizontal: 4.sp,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                SliverToBoxAdapter(child: SizedBox(height: 10.sp)),

                // ── Contextual tab banner (Pending / Rejected) ──────────────────
                if (_tabs[_tabController.index] == 'Pending') ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20.sp, 0, 20.sp, 14.sp),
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
                      padding: EdgeInsets.fromLTRB(20.sp, 0, 20.sp, 14.sp),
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
                          horizontal: 20.sp,
                          vertical: 4.sp,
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

                SliverToBoxAdapter(child: SizedBox(height: 120.sp)),
              ],
            );
          },
        ),
      ),
    );
  }
}
