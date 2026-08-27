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
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/seller_profile_card.dart';
import 'package:cell_it/core/widgets/dialogs/action_confirmation_dialog.dart';
// ── Stat data ─────────────────────────────────────────────────────────────────

// Weekly chart data (Mon–Sun)

// ────────────────────────────────────────────────────────────────────────────
class MyAdDetailScreen extends StatefulWidget {
  final MyAdModel ad;
  final VoidCallback? onBackTap;

  const MyAdDetailScreen({super.key, required this.ad, this.onBackTap});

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

  Widget _buildInfoCard(
    MyAdModel ad,
    MyAdDetailResponseModel? detailResponse, [
    bool isTablet = false,
  ]) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.whiteColor.withValues(alpha: 0.7)),
      ),
      padding: EdgeInsets.all(isTablet ? 16.sp : 16.sp),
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
                    fontSize: isTablet ? 20.sp : 24.sp,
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
          SizedBox(height: isTablet ? 4.sp : 4.sp),
          Text(
            ad.title,
            style: AppTextStyles.title2.copyWith(
              color: AppColors.titleTextColor,
              fontWeight: FontWeight.w600,
              fontSize: isTablet ? 15.sp : 14.sp,
            ),
          ),
          SizedBox(height: isTablet ? 8.sp : 10.sp),
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: isTablet ? 16.sp : 14.sp,
                color: AppColors.stepperTextColor,
              ),
              SizedBox(width: 4.sp),
              Text(
                '${ad.location}  ',
                style: AppTextStyles.descriptions.copyWith(
                  color: AppColors.cardLightTextColor,
                  fontSize: isTablet ? 13.sp : 12.sp,
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: isTablet ? 16.sp : 14.sp,
                color: AppColors.stepperTextColor,
              ),
              const Spacer(),
              Text(
                ad.date,
                style: AppTextStyles.descriptions.copyWith(
                  color: AppColors.cardLightTextColor,
                  fontSize: isTablet ? 13.sp : 12.sp,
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
      padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 10.sp),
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
                    height: 280.sp,
                    width: double.infinity,
                    child: ImageHeader(
                      imageUrl: ad.imageUrl,
                      videoUrl: (detailResponse?.data?.videoUrl != null &&
                              detailResponse!.data!.videoUrl!.trim().isNotEmpty)
                          ? detailResponse.data!.videoUrl
                          : ad.videoUrl,
                    ),
                  ),
                ),
                SizedBox(height: 12.sp),
                Container(
                  height: 40.sp,
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    padding: EdgeInsets.zero,
                    labelPadding: EdgeInsets.symmetric(horizontal: 16.sp),
                    indicator: UnderlineTabIndicator(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(99.r),
                      ),
                      borderSide: BorderSide(
                        color: AppColors.stepperTextColor,
                        width: 2.5,
                      ),
                      insets: EdgeInsets.symmetric(horizontal: -4.sp),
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
                    tabs: _tabs.map((t) => Tab(text: t, height: 40.sp)).toList(),
                  ),
                ),
                SizedBox(height: 12.sp),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: isRejectedOrPending
                      ? _buildRejectedTabBody(_tabController.index, ad)
                      : _buildTabBody(_tabController.index, ad, detailResponse),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.sp),
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoCard(ad, detailResponse, true),
                SizedBox(height: 10.sp),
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
    final isTablet = Responsive.isTablet(context);
    if (isTablet) {
      return Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: AppBar(
          backgroundColor: AppColors.whiteColor,
          elevation: 0,
          leading: IconButton(
            icon: Image.asset(AppImages.arrowleft, height: 24.sp, width: 24.sp),
            onPressed: () {
              if (widget.onBackTap != null) {
                widget.onBackTap!();
              } else if (Navigator.canPop(context)) {
                Navigator.pop(context, true);
              }
            },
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
            SizedBox(width: 8.sp),
            AppBarAction(
              imagePath: AppImages.editAd,
              imageColor: AppColors.stepperTextColor,
              bg: AppColors.containercolor,
              onTap: () => _navigateToEdit(context, ad),
            ),
            SizedBox(width: 8.sp),
            AppBarAction(
              imagePath: AppImages.share,
              bg: AppColors.containerColor,
              isBgSolid: true,
              onTap: () {
                ShareHelper.shareAd(
                  context: context,
                  imageUrl: ad.imageUrl,
                  text: 'Check out this amazing product: ${ad.title} for ${ad.price} on Cell It!\n\nTap the link below to view it in the app:\ncellit://ad/${ad.id}',
                );
              },
            ),
            SizedBox(width: 8.sp),
            Builder(
              builder: (buttonCtx) {
                return AppBarAction(
                  imagePath: AppImages.threedots,
                  bg: AppColors.cardLightTextColor,
                  isBgSolid: true,
                  onTap: () {
                    _showTabletOptionsMenu(buttonCtx);
                  },
                );
              },
            ),
            SizedBox(width: 8.sp),
          ],
        ),
        body: BlocBuilder<MyAdDetailBloc, MyAdDetailState>(
          builder: (context, state) {
            MyAdDetailResponseModel? detailResponse;
            if (state is MyAdDetailLoaded) {
              detailResponse = state.detail;
            }
            return _buildTabletBody(context, ad, detailResponse);
          },
        ),
      );
    }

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
        appBar: null,
        body: BlocBuilder<MyAdDetailBloc, MyAdDetailState>(
          builder: (context, state) {
            MyAdDetailResponseModel? detailResponse;
            if (state is MyAdDetailLoaded) {
              detailResponse = state.detail;
            }

            return NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                // ── Sliver app bar with image ──────────────────────────────────
                SliverAppBar(
                  actionsPadding: EdgeInsets.only(right: 16.sp),
                  pinned: true,
                  backgroundColor: AppColors.whiteColor,
                  elevation: 0,
                  leading: GestureDetector(
                    onTap: () => Navigator.pop(context, true),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Image.asset(
                        AppImages.arrowleft,
                        height: 24.sp,
                        width: 24.sp,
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
                    SizedBox(width: 8.sp),
                    AppBarAction(
                      imagePath: AppImages.editAd,
                      imageColor: AppColors.stepperTextColor,

                      bg: AppColors.containercolor,
                      onTap: () => _navigateToEdit(context, ad),
                    ),
                    SizedBox(width: 8.sp),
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
                    SizedBox(width: 8.sp),
                    Builder(
                      builder: (buttonCtx) {
                        return AppBarAction(
                          imagePath: AppImages.threedots,
                          bg: AppColors.cardLightTextColor,
                          isBgSolid: true,
                          onTap: () {
                            _showOptionsBottomSheet(context);
                          },
                        );
                      },
                    ),
                    SizedBox(width: 8.sp),
                  ],
                ),
              ],
              body: CustomScrollView(
                      slivers: [
                        // ── Image Header (Video Player / Cover) ──────────────────────
                        SliverToBoxAdapter(
                          child: Container(
                            color: AppColors.whiteColor,
                            padding: EdgeInsets.symmetric(horizontal: 16.sp),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12.r),
                              child: SizedBox(
                                height: 201.sp,
                                width: double.infinity,
                                child: ImageHeader(
                                  imageUrl: ad.imageUrl,
                                  videoUrl: (detailResponse?.data?.videoUrl !=
                                              null &&
                                          detailResponse!.data!.videoUrl!
                                              .trim()
                                              .isNotEmpty)
                                      ? detailResponse.data!.videoUrl
                                      : ad.videoUrl,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(child: SizedBox(height: 10.sp)),
                        // ── Price + status + title + location ──────────────────────
                        SliverToBoxAdapter(
                          child: Container(
                            margin: EdgeInsets.symmetric(
                              horizontal: 16.sp,
                              vertical: 11.sp,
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
                            padding: EdgeInsets.symmetric(horizontal: 16.sp),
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
                                SizedBox(height: 5.sp),
                                // Title
                                Text(
                                  ad.title,
                                  style: AppTextStyles.title2.copyWith(
                                    color: AppColors.blackTextColor,

                                    fontSize: 12.9.sp,
                                  ),
                                ),
                                SizedBox(height: 5.sp),
                                // Location row
                                Row(
                                  children: [
                                    Image.asset(
                                      AppImages.locationIcon,
                                      height: 15.sp,
                                      width: 15.sp,
                                    ),
                                    SizedBox(width: 2.sp),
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
                                SizedBox(height: 14.sp),
                              ],
                            ),
                          ),
                        ),

                        // // ── Sticky tab bar ─────────────────────────────────────────
                        SliverPadding(
                          padding: EdgeInsets.symmetric(horizontal: 16.sp),
                          sliver: SliverPersistentHeader(
                            pinned: true,
                            delegate: TabBarDelegate(
                              tabBar: TabBar(
                                controller: _tabController,
                                isScrollable: true,
                                tabAlignment: TabAlignment.start,
                                padding: EdgeInsets.symmetric(horizontal: 16.sp),
                                labelPadding: EdgeInsets.symmetric(
                                  horizontal: 14.sp,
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
                                    horizontal: -4.sp,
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
                                    .map((t) => Tab(text: t, height: 40.sp))
                                    .toList(),
                              ),
                            ),
                          ),
                        ),

                        // ── Tab body ───────────────────────────────────────────────
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.only(top: 10.sp),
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

                        SliverToBoxAdapter(child: SizedBox(height: 40.sp)),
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
              SizedBox(height: 5.sp),
              Center(
                child: Container(
                  width: 36.sp,
                  height: 5.sp,
                  decoration: BoxDecoration(
                    color: AppColors.ScrollColor, // #D9D9D9
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                ),
              ),
              SizedBox(height: 12.sp),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.sp),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Image.asset(
                        AppImages.arrowleft,
                        width: 24.sp,
                        height: 24.sp,
                      ),
                    ),
                    SizedBox(width: 28.sp),
                    Text('Options', style: AppTextStyles.headerText),
                  ],
                ),
              ),
              SizedBox(height: 20.sp),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 42.sp),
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
              SizedBox(height: 35.sp),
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
    final isTablet = Responsive.isTablet(context);
    return PopupMenuItem<String>(
      value: value,
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 14.sp : 16.sp,
        vertical: isTablet ? 8.sp : 8.sp,
      ),
      height: isTablet ? 44.sp : 48.sp,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: isTablet ? 30.sp : 32.sp,
            height: isTablet ? 30.sp : 32.sp,
            decoration: BoxDecoration(
              color: isDestructive
                  ? AppColors.bannerColor1
                  : const Color(0xFFF1F1F1),
              borderRadius: BorderRadius.circular(isTablet ? 8.r : 10.r),
            ),
            padding: EdgeInsets.all(isTablet ? 6.sp : 8.sp),
            child: Image.asset(
              imagePath,
              color: isDestructive
                  ? AppColors.redColor1
                  : AppColors.titleTextColor,
            ),
          ),
          SizedBox(width: isTablet ? 10.sp : 12.sp),
          Text(
            label,
            style: AppTextStyles.bodyMedium19.copyWith(
              fontSize: isTablet ? 13.sp : 14.sp,
              fontWeight: FontWeight.w600,
              color: isDestructive
                  ? AppColors.redColor1
                  : AppColors.titleTextColor,
            ),
          ),
          SizedBox(width: isTablet ? 16.sp : 24.sp),
        ],
      ),
    );
  }

  void _showTabletOptionsMenu(BuildContext buttonContext) async {
    final RenderBox? renderBox =
        buttonContext.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final overlayState = Overlay.maybeOf(context);
    final RenderBox? overlay =
        overlayState?.context.findRenderObject() as RenderBox?;
    if (overlay == null) return;

    final Offset topLeft = renderBox.localToGlobal(
      Offset.zero,
      ancestor: overlay,
    );
    final Offset bottomRight = renderBox.localToGlobal(
      renderBox.size.bottomRight(Offset.zero),
      ancestor: overlay,
    );

    final isTablet = Responsive.isTablet(context);
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromLTRB(
        topLeft.dx - (isTablet ? 160.sp : 120.sp),
        bottomRight.dy + (isTablet ? 4.sp : 8.sp),
        bottomRight.dx,
        bottomRight.dy + (isTablet ? 4.sp : 8.sp),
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
              SizedBox(width: 8.sp),
              AppBarAction(
                imagePath: AppImages.click,

                bg: AppColors.bannerColor1, // #FFDFDB
                isBgSolid: true,
                onTap: () {},
              ),
            ],
            SizedBox(width: 16.sp),
          ],
        ),
        body: BlocBuilder<MyAdDetailBloc, MyAdDetailState>(
          builder: (context, state) {
            MyAdDetailResponseModel? detailResponse;
            if (state is MyAdDetailLoaded) {
              detailResponse = state.detail;
            }


            return ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 8.sp),
              children: [
                // 1. Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: SizedBox(
                    height: 220.sp,
                    child: ImageHeader(
                      imageUrl: ad.imageUrl,
                      videoUrl: (detailResponse?.data?.videoUrl != null &&
                              detailResponse!.data!.videoUrl!.trim().isNotEmpty)
                          ? detailResponse.data!.videoUrl
                          : ad.videoUrl,
                    ),
                  ),
                ),
                SizedBox(height: 16.sp),

                // 2. Title Block
                Container(
                  padding: EdgeInsets.all(16.sp),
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
                      SizedBox(height: 4.sp),
                      Text(
                        ad.title,
                        style: AppTextStyles.title2.copyWith(
                          color: AppColors.titleTextColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 14.sp,
                        ),
                      ),
                      SizedBox(height: 10.sp),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 14.sp,
                            color: AppColors.stepperTextColor, // #4C6FFF
                          ),
                          SizedBox(width: 4.sp),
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
                SizedBox(height: 12.sp),

                // 3. Status Banner
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.sp,
                    vertical: 12.sp,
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
                      SizedBox(width: 8.sp),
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
                              SizedBox(height: 2.sp),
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
                SizedBox(height: 12.sp),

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
                    labelPadding: EdgeInsets.symmetric(horizontal: 16.sp),
                    indicator: UnderlineTabIndicator(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(99.r),
                      ),
                      borderSide: BorderSide(
                        color: AppColors.stepperTextColor,
                        width: 2.0,
                      ),
                      insets: EdgeInsets.symmetric(horizontal: -4.sp),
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
                SizedBox(height: 12.sp),

                // 5. Tab Body
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: _buildRejectedTabBody(_tabController.index, ad),
                ),
                SizedBox(height: 40.sp),
              ],
            );
          },
        ),
      ),
    );
  }
}
