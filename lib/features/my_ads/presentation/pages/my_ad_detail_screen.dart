import 'dart:math';
import 'package:share_plus/share_plus.dart';
import 'package:cell_it/core/utils/share_helper.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_event.dart';
import 'package:cell_it/features/my_ads/presentation/pages/edit_ad_screen.dart';
import 'package:cell_it/features/my_ads/presentation/pages/promote_ad_screen.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/analytics_tab.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/app_bar_action.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/bottom_sheet_option.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/condition_badge.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/details_tab.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/image_header.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/overview_tab.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/photos_tab.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/rejected_overview_tab.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/tab_bar_delegate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_state.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';
import 'package:cell_it/features/ad_details/presentation/bloc/recommended_ads_bloc/recommended_ads_bloc.dart';
import 'package:cell_it/features/ad_details/presentation/bloc/recommended_ads_bloc/recommended_ads_event.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_recommended_section.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/seller_profile_card.dart';
import 'package:cell_it/features/home/presentation/widgets/home_top_bar.dart';
import 'package:cell_it/features/home/presentation/widgets/tablet_navigation_bar.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/search/presentation/pages/search_screen.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';
import 'package:cell_it/core/widgets/dialogs/action_confirmation_dialog.dart';
// ── Stat data ─────────────────────────────────────────────────────────────────

// Weekly chart data (Mon–Sun)

// ────────────────────────────────────────────────────────────────────────────
class MyAdDetailScreen extends StatefulWidget {
  final MyAdModel ad;

  const MyAdDetailScreen({super.key, required this.ad});

  @override
  State<MyAdDetailScreen> createState() => _MyAdDetailScreenState();
}

class _MyAdDetailScreenState extends State<MyAdDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late List<String> _tabs;

  @override
  void initState() {
    super.initState();
    if (widget.ad.status == 'rejected' || widget.ad.status == 'pending') {
      _tabs = ['Overview', 'Details']; // , 'Photos'
    } else {
      _tabs = ['Analytics', 'Overview', 'Details']; // , 'Photos'
    }
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _navigateToEdit(BuildContext context, MyAdModel ad) async {
    final result = await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(builder: (_) => EditAdScreenProvider(adId: ad.id)),
    );
    if (result == true && context.mounted) {
      context.read<MyAdDetailBloc>().add(FetchMyAdDetail(ad.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ad = widget.ad;

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            final id = widget.ad.id.isNotEmpty
                ? widget.ad.id
                : '6a2109c098ab72505f75ba47';
            return RecommendedAdsBloc()..add(FetchRecommendedAds(id));
          },
        ),
      ],
      child: BlocListener<MyAdDetailBloc, MyAdDetailState>(
        listener: (context, state) {
          if (state is MyAdDetailActionSuccess) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
            if (state.message.toLowerCase().contains('delete')) {
              Navigator.pop(context, true);
            }
          } else if (state is MyAdDetailActionError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        child: _buildMainContent(context, ad),
      ),
    );
  }

  String _formatDate(String? isoString) {
    if (isoString == null || isoString.isEmpty) return 'Jan 2022';
    try {
      final date = DateTime.parse(isoString);
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return 'Jan 2022';
    }
  }

  Widget _buildInfoCard(MyAdModel ad, MyAdDetailResponseModel? detailResponse) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.whiteColor.withValues(alpha: 0.7)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  ad.price,
                  style: AppTextStyles.title.copyWith(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.titleTextColor,
                  ),
                ),
              ),
              ConditionBadge(
                condition: detailResponse?.data?.status ?? ad.status,
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            ad.title,
            style: AppTextStyles.title2.copyWith(
              color: AppColors.titleTextColor,
              fontWeight: FontWeight.w600,
              fontSize: 14.sp,
            ),
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 14.sp,
                color: AppColors.stepperTextColor,
              ),
              SizedBox(width: 4.w),
              Text(
                '${ad.location}  ',
                style: AppTextStyles.descriptions.copyWith(
                  color: AppColors.cardLightTextColor,
                  fontSize: 12.sp,
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 14.sp,
                color: AppColors.stepperTextColor,
              ),
              const Spacer(),
              Text(
                ad.date,
                style: AppTextStyles.descriptions.copyWith(
                  color: AppColors.cardLightTextColor,
                  fontSize: 12.sp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabletBody(
    BuildContext context,
    MyAdModel ad,
    MyAdDetailResponseModel? detailResponse,
  ) {
    final isRejectedOrPending =
        ad.status == 'rejected' || ad.status == 'pending';

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: SizedBox(
                    height: 380.h,
                    width: double.infinity,
                    child: ImageHeader(
                      imageUrl: ad.imageUrl,
                      videoUrl: detailResponse?.data?.videoUrl,
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    padding: EdgeInsets.zero,
                    labelPadding: EdgeInsets.symmetric(horizontal: 16.w),
                    indicator: UnderlineTabIndicator(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(99.r),
                      ),
                      borderSide: BorderSide(
                        color: AppColors.stepperTextColor,
                        width: 2.0,
                      ),
                      insets: EdgeInsets.symmetric(horizontal: -4.w),
                    ),
                    labelColor: AppColors.stepperTextColor,
                    unselectedLabelColor: AppColors.cardLightTextColor,
                    labelStyle: AppTextStyles.descriptions2.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.sp,
                    ),
                    unselectedLabelStyle: AppTextStyles.descriptions.copyWith(
                      fontWeight: FontWeight.w500,
                      fontSize: 13.sp,
                    ),
                    dividerColor: Colors.transparent,
                    tabs: _tabs.map((t) => Tab(text: t, height: 44.h)).toList(),
                  ),
                ),
                SizedBox(height: 12.h),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: isRejectedOrPending
                      ? _buildRejectedTabBody(_tabController.index, ad)
                      : _buildTabBody(_tabController.index, ad, detailResponse),
                ),
              ],
            ),
          ),
          SizedBox(width: 24.w),
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoCard(ad, detailResponse),
                SizedBox(height: 16.h),
                SellerProfileCard(
                  userName: detailResponse?.data?.user?.name ?? 'Unknown User',
                  memberSince: _formatDate(
                    detailResponse?.data?.user?.createdAt,
                  ),
                  listingCount: detailResponse?.data?.user?.adsCount ?? 0,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(BuildContext context, MyAdModel ad) {
    if (ad.status == 'rejected' || ad.status == 'pending') {
      return _buildStatusBasedLayout(context, ad);
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, true);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: Responsive.isTablet(context) ? const HomeTopBar() : null,
        body: BlocBuilder<MyAdDetailBloc, MyAdDetailState>(
          builder: (context, state) {
            MyAdDetailResponseModel? detailResponse;
            if (state is MyAdDetailLoaded) {
              detailResponse = state.detail;
            }

            return NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                if (Responsive.isTablet(context))
                  SliverToBoxAdapter(
                    child: Container(
                      color: AppColors.whiteColor,
                      padding: EdgeInsets.fromLTRB(33.w, 17.h, 34.w, 20.h),
                      child: Column(
                        children: [
                          CustomSearchTextField(
                            imagePath: AppImages.searchIcon,
                            searchController: TextEditingController(),
                            hintText: 'Search for products',
                            readOnly: true,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const SearchScreen(),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: 15.h),
                          TabletNavigationBar(
                            activeIndex: 3,
                            onHomeTap: () => Navigator.of(
                              context,
                            ).popUntil((route) => route.isFirst),
                            onChatTap: () => Navigator.of(
                              context,
                            ).popUntil((route) => route.isFirst),
                            onMyAdsTap: () => Navigator.of(
                              context,
                            ).popUntil((route) => route.isFirst),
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
                      ),
                    ),
                  ),
                // ── Sliver app bar with image ──────────────────────────────────
                SliverAppBar(
                  actionsPadding: EdgeInsets.only(right: 16.w),
                  pinned: true,
                  backgroundColor: AppColors.whiteColor,
                  elevation: 0,
                  leading: GestureDetector(
                    onTap: () => Navigator.pop(context, true),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Image.asset(
                        AppImages.arrowleft,
                        height: 24.h,
                        width: 24.w,
                      ),
                    ),
                  ),
                  actions: [
                    AppBarAction(
                      imagePath: AppImages.boster,
                      bg: AppColors.boosterColor,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PromoteAdScreen(ad: ad),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    AppBarAction(
                      imagePath: AppImages.editAd,
                      imageColor: AppColors.stepperTextColor,

                      bg: AppColors.containercolor,
                      onTap: () => _navigateToEdit(context, ad),
                    ),
                    SizedBox(width: 8.w),
                    AppBarAction(
                      imagePath: AppImages.share,

                      bg: AppColors.containerColor,
                      isBgSolid: true,
                      onTap: () {
                        ShareHelper.shareAd(
                          context: context,
                          imageUrl: ad.imageUrl,
                          text: 'Check out this amazing product: ${ad.title} for ${ad.price} on Cell It!\n\nTap the link below to view it in the app:\nhttps://cell-it-7ba63.web.app/ad/${ad.id}',
                        );
                      },
                    ),
                    SizedBox(width: 8.w),
                    Builder(
                      builder: (buttonCtx) {
                        return AppBarAction(
                          imagePath: AppImages.threedots,
                          bg: AppColors.cardLightTextColor,
                          isBgSolid: true,
                          onTap: () {
                            if (Responsive.isTablet(context)) {
                              _showTabletOptionsMenu(buttonCtx);
                            } else {
                              _showOptionsBottomSheet(context);
                            }
                          },
                        );
                      },
                    ),
                    SizedBox(width: 8.w),
                  ],
                ),
              ],
              body: Responsive.isTablet(context)
                  ? _buildTabletBody(context, ad, detailResponse)
                  : CustomScrollView(
                      slivers: [
                        // ── Image Header (Video Player / Cover) ──────────────────────
                        SliverToBoxAdapter(
                          child: Container(
                            color: AppColors.whiteColor,
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12.r),
                              child: SizedBox(
                                height: 201.h,
                                width: double.infinity,
                                child: ImageHeader(
                                  imageUrl: ad.imageUrl,
                                  videoUrl: detailResponse?.data?.videoUrl,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(child: SizedBox(height: 10.h)),
                        // ── Price + status + title + location ──────────────────────
                        SliverToBoxAdapter(
                          child: Container(
                            margin: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 11.h,
                            ),

                            decoration: BoxDecoration(
                              color: AppColors.whiteColor,
                              borderRadius: BorderRadius.circular(10.r),
                              border: Border.all(
                                color: AppColors.whiteColor.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                            ),
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Price row + badge
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        ad.price,
                                        style: AppTextStyles.title.copyWith(
                                          fontSize: 29.sp,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.blackTextColor,
                                        ),
                                      ),
                                    ),
                                    ConditionBadge(
                                      condition:
                                          detailResponse?.data?.status ??
                                          ad.status,
                                    ),
                                  ],
                                ),
                                SizedBox(height: 5.h),
                                // Title
                                Text(
                                  ad.title,
                                  style: AppTextStyles.title2.copyWith(
                                    color: AppColors.blackTextColor,

                                    fontSize: 12.9.sp,
                                  ),
                                ),
                                SizedBox(height: 5.h),
                                // Location row
                                Row(
                                  children: [
                                    Image.asset(
                                      AppImages.locationIcon,
                                      height: 15.h,
                                      width: 15.w,
                                    ),
                                    SizedBox(width: 2.w),
                                    Text(
                                      '${ad.location}  ',
                                      style: AppTextStyles.descriptions
                                          .copyWith(
                                            color: AppColors.cardLightTextColor,
                                            fontWeight: FontWeight.w400,
                                            fontSize: 10.sp,
                                          ),
                                    ),
                                    Icon(
                                      Icons.chevron_right,
                                      size: 22.sp,
                                      color: AppColors.stepperTextColor,
                                    ),
                                    const Spacer(),
                                    Text(
                                      ad.date,
                                      style: AppTextStyles.cardText.copyWith(
                                        color: AppColors.cardLightTextColor,
                                        fontSize: 10.sp,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 14.h),
                              ],
                            ),
                          ),
                        ),

                        // // ── Sticky tab bar ─────────────────────────────────────────
                        SliverPadding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          sliver: SliverPersistentHeader(
                            pinned: true,
                            delegate: TabBarDelegate(
                              tabBar: TabBar(
                                controller: _tabController,
                                isScrollable: true,
                                tabAlignment: TabAlignment.start,
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                labelPadding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                ),
                                indicator: UnderlineTabIndicator(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(99.r),
                                  ),
                                  borderSide: BorderSide(
                                    color: AppColors.stepperTextColor,
                                    width: 2.0,
                                  ),
                                  insets: EdgeInsets.symmetric(
                                    horizontal: -4.w,
                                  ),
                                ),
                                labelColor: AppColors.stepperTextColor,
                                unselectedLabelColor:
                                    AppColors.cardLightTextColor,
                                labelStyle: AppTextStyles.cardText2.copyWith(
                                  color: AppColors.stepperTextColor,
                                ),
                                unselectedLabelStyle: AppTextStyles.cardText2
                                    .copyWith(color: AppColors.TabColor),
                                dividerColor: AppColors.borderOutlineColor,
                                dividerHeight: 1,
                                tabs: _tabs
                                    .map((t) => Tab(text: t, height: 40.h))
                                    .toList(),
                              ),
                            ),
                          ),
                        ),

                        // ── Tab body ───────────────────────────────────────────────
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.only(top: 10.h),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              child: _buildTabBody(
                                _tabController.index,
                                ad,
                                detailResponse,
                              ),
                            ),
                          ),
                        ),

                        SliverToBoxAdapter(child: SizedBox(height: 40.h)),
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTabBody(
    int index,
    MyAdModel ad,
    MyAdDetailResponseModel? detailResponse,
  ) {
    switch (index) {
      case 0:
        return AnalyticsTab(
          key: const ValueKey('analytics'),
          ad: ad,
          detailResponse: detailResponse,
        );
      case 1:
        return OverviewTab(
          key: const ValueKey('overview'),
          ad: ad,
          detailResponse: detailResponse,
        );
      case 2:
        return DetailsTab(
          key: const ValueKey('details'),
          ad: ad,
          detailResponse: detailResponse,
        );
      // case 3:
      //   return PhotosTab(
      //     key: const ValueKey('photos'),
      //     ad: ad,
      //     detailResponse: detailResponse,
      //   );
      default:
        return const SizedBox();
    }
  }

  Widget _buildRejectedTabBody(int index, MyAdModel ad) {
    switch (index) {
      case 0:
        return RejectedOverviewTab(key: const ValueKey('overview_rej'), ad: ad);
      case 1:
        return DetailsTab(key: const ValueKey('details_rej'), ad: ad);
      // case 2:
      //   return PhotosTab(key: const ValueKey('photos_rej'), ad: ad);
      default:
        return const SizedBox();
    }
  }

  void _showOptionsBottomSheet(BuildContext context) {
    final bloc = context.read<MyAdDetailBloc>();
    final adId = widget.ad.id;
    AppBottomSheet.show(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.whiteColor,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) {
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 5.h),
              Center(
                child: Container(
                  width: 36.w,
                  height: 5.h,
                  decoration: BoxDecoration(
                    color: AppColors.ScrollColor, // #D9D9D9
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Image.asset(
                        AppImages.arrowleft,
                        width: 24.w,
                        height: 24.w,
                      ),
                    ),
                    SizedBox(width: 28.w),
                    Text('Options', style: AppTextStyles.headerText),
                  ],
                ),
              ),
              SizedBox(height: 20.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 42.w),
                child: Column(
                  children: [
                    BottomSheetOption(
                      imagePath: AppImages.editAd,
                      label: 'Edit Ad',
                      onTap: () {
                        Navigator.pop(context);
                        _navigateToEdit(context, widget.ad);
                      },
                    ),
                    BottomSheetOption(
                      imagePath: AppImages.promoteAd,
                      label: 'Promote Ad',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PromoteAdScreen(ad: widget.ad),
                          ),
                        );
                      },
                    ),
                    BottomSheetOption(
                      imagePath: AppImages.pauseAd,
                      label: 'Pause Ad',
                      onTap: () {
                        Navigator.pop(context);
                        bloc.add(PauseAdEvent(adId));
                      },
                    ),
                    BottomSheetOption(
                      imagePath: AppImages.reactive,
                      label: 'Reactivate Ad',
                      onTap: () {
                        Navigator.pop(context);
                        bloc.add(ReactivateAdEvent(adId));
                      },
                    ),
                    BottomSheetOption(
                      imagePath: AppImages.markasSold,
                      label: 'Mark as Sold',
                      onTap: () {
                        Navigator.pop(context);
                        bloc.add(MarkAdSoldEvent(adId));
                      },
                    ),
                    BottomSheetOption(
                      imagePath: AppImages.deleteIcon,
                      label: 'Delete Ad',
                      isDestructive: true,
                      onTap: () {
                        Navigator.pop(context);
                        showDialog(
                          context: context,
                          builder: (context) => ActionConfirmationDialog(
                            title: 'Delete Ad',
                            subtitle:
                                'Are you sure you want to delete this\nAd?',
                            isDestructive: true,
                            onYes: () {
                              bloc.add(DeleteAdEvent(adId));
                            },
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: 35.h),
            ],
          ),
        );
      },
    );
  }

  PopupMenuItem<String> _buildPopupOption(
    String value,
    String label,
    String imagePath, {
    bool isDestructive = false,
  }) {
    return PopupMenuItem<String>(
      value: value,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      height: 48.h,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32.w,
            height: 32.h,
            decoration: BoxDecoration(
              color: isDestructive
                  ? AppColors.bannerColor1
                  : const Color(0xFFF1F1F1),
              borderRadius: BorderRadius.circular(10.r),
            ),
            padding: EdgeInsets.all(8.w),
            child: Image.asset(
              imagePath,
              color: isDestructive
                  ? AppColors.redColor1
                  : AppColors.titleTextColor,
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            label,
            style: AppTextStyles.bodyMedium19.copyWith(
              fontSize: 14.sp,
              color: isDestructive
                  ? AppColors.redColor1
                  : AppColors.titleTextColor,
            ),
          ),
          SizedBox(width: 24.w),
        ],
      ),
    );
  }

  void _showTabletOptionsMenu(BuildContext buttonContext) async {
    final RenderBox renderBox = buttonContext.findRenderObject() as RenderBox;
    final RenderBox overlay =
        Navigator.of(context).overlay!.context.findRenderObject() as RenderBox;

    final Offset topLeft = renderBox.localToGlobal(
      Offset.zero,
      ancestor: overlay,
    );
    final Offset bottomRight = renderBox.localToGlobal(
      renderBox.size.bottomRight(Offset.zero),
      ancestor: overlay,
    );

    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromLTRB(
        topLeft.dx,
        bottomRight.dy + 8.h,
        bottomRight.dx,
        bottomRight.dy + 8.h,
      ),
      Offset.zero & overlay.size,
    );

    final bloc = context.read<MyAdDetailBloc>();
    final adId = widget.ad.id;

    final result = await showMenu<String>(
      context: context,
      color: AppColors.whiteColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      position: position,
      items: [
        _buildPopupOption('edit', 'Edit Ad', AppImages.editAd),
        _buildPopupOption('promote', 'Promote Ad', AppImages.promoteAd),
        _buildPopupOption('pause', 'Pause Ad', AppImages.pauseAd),
        _buildPopupOption('reactivate', 'Reactivate Ad', AppImages.reactive),
        _buildPopupOption('sold', 'Mark as Sold', AppImages.markasSold),
        _buildPopupOption(
          'delete',
          'Delete Ad',
          AppImages.deleteIcon,
          isDestructive: true,
        ),
      ],
    );

    if (result != null && mounted) {
      switch (result) {
        case 'edit':
          _navigateToEdit(context, widget.ad);
          break;
        case 'promote':
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => PromoteAdScreen(ad: widget.ad)),
          );
          break;
        case 'pause':
          bloc.add(PauseAdEvent(adId));
          break;
        case 'reactivate':
          bloc.add(ReactivateAdEvent(adId));
          break;
        case 'sold':
          bloc.add(MarkAdSoldEvent(adId));
          break;
        case 'delete':
          showDialog(
            context: context,
            builder: (context) => ActionConfirmationDialog(
              title: 'Delete Ad',
              subtitle: 'Are you sure you want to delete this\nAd?',
              isDestructive: true,
              onYes: () {
                bloc.add(DeleteAdEvent(adId));
              },
            ),
          );
          break;
      }
    }
  }

  Widget _buildStatusBasedLayout(BuildContext context, MyAdModel ad) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, true);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bgColor, // #F8FAFC
        appBar: AppBar(
          backgroundColor: AppColors.bgColor,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: AppColors.titleTextColor),
            onPressed: () => Navigator.pop(context, true),
          ),
          actions: [
            AppBarAction(
              imagePath: AppImages.editAd,

              bg: AppColors.containercolor, // #D5E9FF
              isBgSolid: true,
              onTap: () => _navigateToEdit(context, ad),
            ),
            if (ad.status == 'pending') ...[
              SizedBox(width: 8.w),
              AppBarAction(
                imagePath: AppImages.click,

                bg: AppColors.bannerColor1, // #FFDFDB
                isBgSolid: true,
                onTap: () {},
              ),
            ],
            SizedBox(width: 16.w),
          ],
        ),
        body: BlocBuilder<MyAdDetailBloc, MyAdDetailState>(
          builder: (context, state) {
            MyAdDetailResponseModel? detailResponse;
            if (state is MyAdDetailLoaded) {
              detailResponse = state.detail;
            }

            if (Responsive.isTablet(context)) {
              return _buildTabletBody(context, ad, detailResponse);
            }

            return ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              children: [
                // 1. Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: SizedBox(
                    height: 220.h,
                    child: ImageHeader(
                      imageUrl: ad.imageUrl,
                      videoUrl: detailResponse?.data?.videoUrl,
                    ),
                  ),
                ),
                SizedBox(height: 16.h),

                // 2. Title Block
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              ad.price,
                              style: AppTextStyles.title.copyWith(
                                fontSize: 24.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.titleTextColor,
                              ),
                            ),
                          ),
                          ConditionBadge(
                            condition:
                                detailResponse?.data?.status ?? ad.status,
                          ),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        ad.title,
                        style: AppTextStyles.title2.copyWith(
                          color: AppColors.titleTextColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 14.sp,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 14.sp,
                            color: AppColors.stepperTextColor, // #4C6FFF
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            '${ad.location}  ',
                            style: AppTextStyles.descriptions.copyWith(
                              color: AppColors.cardLightTextColor,
                              fontSize: 12.sp,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            size: 14.sp,
                            color: AppColors.stepperTextColor,
                          ),
                          const Spacer(),
                          Text(
                            ad.date,
                            style: AppTextStyles.descriptions.copyWith(
                              color: AppColors.cardLightTextColor,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12.h),

                // 3. Status Banner
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: ad.status == 'pending'
                        ? AppColors.bannerColor
                        : AppColors.bannerColor1,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        ad.status == 'pending'
                            ? Icons.info_outline
                            : Icons.warning_amber_rounded,
                        color: ad.status == 'pending'
                            ? AppColors.orangeColor
                            : AppColors.redColor1,
                        size: 20.sp,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (ad.status == 'rejected') ...[
                              Text(
                                ad.rejectionTitle ?? 'Policy Violation',
                                style: AppTextStyles.title2.copyWith(
                                  color: AppColors.redColor1,
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 2.h),
                            ],
                            Text(
                              ad.status == 'pending'
                                  ? 'Ads are reviewed within 2–6 hours. You\'ll get a notification when approved.'
                                  : (ad.rejectionReason ??
                                        'Prohibited item — firearms accessories not allowed'),
                              style: AppTextStyles.descriptions.copyWith(
                                color: ad.status == 'pending'
                                    ? AppColors.orangeColor
                                    : AppColors.redColor1,
                                fontSize: 12.sp,
                                fontWeight: ad.status == 'pending'
                                    ? FontWeight.w500
                                    : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12.h),

                // 4. Tabs
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    padding: EdgeInsets.zero,
                    labelPadding: EdgeInsets.symmetric(horizontal: 16.w),
                    indicator: UnderlineTabIndicator(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(99.r),
                      ),
                      borderSide: BorderSide(
                        color: AppColors.stepperTextColor,
                        width: 2.0,
                      ),
                      insets: EdgeInsets.symmetric(horizontal: -4.w),
                    ),
                    labelColor: AppColors.stepperTextColor,
                    unselectedLabelColor: AppColors.cardLightTextColor,
                    labelStyle: AppTextStyles.descriptions2.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.sp,
                    ),
                    unselectedLabelStyle: AppTextStyles.descriptions.copyWith(
                      fontWeight: FontWeight.w500,
                      fontSize: 13.sp,
                    ),
                    dividerColor: Colors.transparent,
                    tabs: const [
                      Tab(text: 'Overview', height: 44),
                      Tab(text: 'Details', height: 44),
                      // Tab(text: 'Photos', height: 44),
                    ],
                  ),
                ),
                SizedBox(height: 12.h),

                // 5. Tab Body
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: _buildRejectedTabBody(_tabController.index, ad),
                ),
                SizedBox(height: 40.h),
              ],
            );
          },
        ),
      ),
    );
  }
}
