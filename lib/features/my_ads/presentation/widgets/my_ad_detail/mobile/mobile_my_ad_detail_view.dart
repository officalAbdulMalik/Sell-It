import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_state.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/app_bar_action.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/image_header.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/video_player_widget.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/my_ad_info_card.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/my_ad_options_bottom_sheet.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/tab_bar_delegate.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/features/my_ads/presentation/utils/my_ads_l10n.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class MobileMyAdDetailView extends StatefulWidget {
  final MyAdModel ad;
  final TabController tabController;
  final List<String> tabs;
  final VoidCallback onNavigateToEdit;
  final VoidCallback onPromote;
  final VoidCallback onShare;
  final VoidCallback onPause;
  final VoidCallback onReactivate;
  final VoidCallback onMarkSold;
  final VoidCallback onDelete;
  final Widget Function(
    int index,
    MyAdModel ad,
    MyAdDetailResponseModel? detailResponse,
  )
  buildTabBody;
  final Widget Function(int index, MyAdModel ad) buildRejectedTabBody;

  const MobileMyAdDetailView({
    super.key,
    required this.ad,
    required this.tabController,
    required this.tabs,
    required this.onNavigateToEdit,
    required this.onPromote,
    required this.onShare,
    required this.onPause,
    required this.onReactivate,
    required this.onMarkSold,
    required this.onDelete,
    required this.buildTabBody,
    required this.buildRejectedTabBody,
  });

  @override
  State<MobileMyAdDetailView> createState() => _MobileMyAdDetailViewState();
}

class _MobileMyAdDetailViewState extends State<MobileMyAdDetailView> {
  /// The resolved video URL used for the player. Starts with the ad initial
  /// URL and is only updated when the detail response provides a *different*
  /// resolved URL, preventing VideoPlayerWidget teardown and _isUserPaused reset.
  late String _resolvedVideoUrl;
  MyAdDetailResponseModel? _detailResponse;

  @override
  void initState() {
    super.initState();
    _resolvedVideoUrl = ApiUrl.resolveUrl(widget.ad.videoUrl ?? '');
    final currentState = context.read<MyAdDetailBloc>().state;
    if (currentState is MyAdDetailLoaded) {
      _detailResponse = currentState.detail;
      final rawDetailUrl = currentState.detail.data?.videoUrl?.trim() ?? '';
      final resolved = rawDetailUrl.isNotEmpty
          ? ApiUrl.resolveUrl(rawDetailUrl)
          : ApiUrl.resolveUrl(widget.ad.videoUrl ?? '');
      if (resolved.isNotEmpty) {
        _resolvedVideoUrl = resolved;
      }
    }
  }

  void _onBlocState(MyAdDetailState state) {
    if (state is MyAdDetailLoaded) {
      final newDetail = state.detail;
      final rawDetailUrl = newDetail.data?.videoUrl?.trim() ?? '';
      final resolved = rawDetailUrl.isNotEmpty
          ? ApiUrl.resolveUrl(rawDetailUrl)
          : ApiUrl.resolveUrl(widget.ad.videoUrl ?? '');
      setState(() {
        _detailResponse = newDetail;
        if (resolved.isNotEmpty && resolved != _resolvedVideoUrl) {
          _resolvedVideoUrl = resolved;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final blocState = context.watch<MyAdDetailBloc>().state;
    final currentDetail = blocState is MyAdDetailLoaded
        ? blocState.detail
        : _detailResponse;

    if (widget.ad.status == 'rejected' || widget.ad.status == 'pending') {
      return _buildStatusBasedLayout(context, currentDetail);
    }
    return _buildStandardLayout(context, currentDetail);
  }

  Widget _buildStandardLayout(
    BuildContext context,
    MyAdDetailResponseModel? currentDetail,
  ) {
    final double bottomInset = MediaQuery.paddingOf(context).bottom;
    final double bottomBarHeight = Responsive.isTablet(context) ? 52.sp : 96.sp;
    final double dynamicBottomPadding = bottomBarHeight + bottomInset + 24.sp;

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        VideoPlayerWidget.pauseAll();
      },
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: null,
        body: BlocListener<MyAdDetailBloc, MyAdDetailState>(
          listener: (context, state) => _onBlocState(state),
          child: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              SliverAppBar(
                actionsPadding: EdgeInsets.only(right: 16.sp),
                pinned: true,
                backgroundColor: AppColors.whiteColor,
                elevation: 0,
                leading: GestureDetector(
                  onTap: () {
                    VideoPlayerWidget.pauseAll();
                    Navigator.pop(context, false);
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Image.asset(
                      AppImages.arrowleft,
                      matchTextDirection: true,
                      height: 24.sp,
                      width: 24.sp,
                    ),
                  ),
                ),
                actions: [
                  // ─── HIDDEN: Promote Ad — feature not released (no backend endpoints yet). Restore by uncommenting.
                  // AppBarAction(
                    // imagePath: AppImages.boster,
                    // bg: AppColors.boosterColor,
                    // onTap: widget.onPromote,
                  // ),
                  // SizedBox(width: 8.sp),
                  AppBarAction(
                    imagePath: AppImages.editAd,
                    imageColor: AppColors.stepperTextColor,
                    bg: AppColors.containercolor,
                    onTap: widget.onNavigateToEdit,
                  ),
                  SizedBox(width: 8.sp),
                  AppBarAction(
                    imagePath: AppImages.share,
                    bg: AppColors.containerColor,
                    isBgSolid: true,
                    onTap: widget.onShare,
                  ),
                  SizedBox(width: 8.sp),
                  AppBarAction(
                    imagePath: AppImages.threedots,
                    bg: AppColors.cardLightTextColor,
                    isBgSolid: true,
                    onTap: () {
                      MyAdOptionsBottomSheet.show(
                        context: context,
                        onEdit: widget.onNavigateToEdit,
                        onPromote: widget.onPromote,
                        onPause: widget.onPause,
                        onReactivate: widget.onReactivate,
                        onMarkSold: widget.onMarkSold,
                        onDelete: widget.onDelete,
                      );
                    },
                  ),
                  SizedBox(width: 8.sp),
                ],
              ),
            ],
            body: CustomScrollView(
              slivers: [
                // Image Header lives OUTSIDE BlocBuilder so it is never torn
                // down on Bloc state changes. ValueKey keeps the same instance.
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
                          key: ValueKey(_resolvedVideoUrl),
                          imageUrl:
                              (currentDetail?.data?.thumbnailUrl != null &&
                                  currentDetail!.data!.thumbnailUrl!
                                      .trim()
                                      .isNotEmpty)
                              ? currentDetail.data!.thumbnailUrl!
                              : widget.ad.imageUrl,
                          videoUrl: _resolvedVideoUrl.isNotEmpty
                              ? _resolvedVideoUrl
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: SizedBox(height: 10.sp)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.sp),
                    child: MyAdInfoCard(
                      ad: widget.ad,
                      detailResponse: currentDetail,
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: SizedBox(height: 10.sp)),
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 16.sp),
                  sliver: SliverPersistentHeader(
                    pinned: true,
                    delegate: TabBarDelegate(
                      tabBar: TabBar(
                        controller: widget.tabController,
                        isScrollable: true,
                        tabAlignment: TabAlignment.start,
                        padding: EdgeInsets.symmetric(horizontal: 16.sp),
                        labelPadding: EdgeInsets.symmetric(horizontal: 14.sp),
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
                        labelStyle: AppTextStyles.cardText2.copyWith(
                          color: AppColors.stepperTextColor,
                        ),
                        unselectedLabelStyle: AppTextStyles.cardText2.copyWith(
                          color: AppColors.TabColor,
                        ),
                        dividerColor: AppColors.borderOutlineColor,
                        dividerHeight: 1,
                        tabs: widget.tabs
                            .map(
                              (t) => Tab(
                                text: MyAdsL10n.tab(context.l10n, t),
                                height: 40.sp,
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: 10.sp),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: widget.buildTabBody(
                        widget.tabController.index,
                        widget.ad,
                        currentDetail,
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(height: dynamicBottomPadding),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBasedLayout(
    BuildContext context,
    MyAdDetailResponseModel? currentDetail,
  ) {
    final double bottomInset = MediaQuery.paddingOf(context).bottom;
    final double bottomBarHeight = Responsive.isTablet(context) ? 52.sp : 96.sp;
    final double dynamicBottomPadding = bottomBarHeight + bottomInset + 24.sp;

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        VideoPlayerWidget.pauseAll();
      },
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: AppBar(
          backgroundColor: AppColors.bgColor,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: AppColors.titleTextColor),
            onPressed: () {
              VideoPlayerWidget.pauseAll();
              Navigator.pop(context, false);
            },
          ),
          actions: [
            AppBarAction(
              imagePath: AppImages.editAd,
              bg: AppColors.containercolor,
              isBgSolid: true,
              onTap: widget.onNavigateToEdit,
            ),
            if (widget.ad.status == 'pending') ...[
              SizedBox(width: 8.sp),
              AppBarAction(
                imagePath: AppImages.click,
                bg: AppColors.bannerColor1,
                isBgSolid: true,
                onTap: () {},
              ),
            ],
            SizedBox(width: 16.sp),
          ],
        ),
        body: BlocListener<MyAdDetailBloc, MyAdDetailState>(
          listener: (context, state) => _onBlocState(state),
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 8.sp),
            children: [
              // Image lives OUTSIDE BlocBuilder
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: SizedBox(
                  height: 220.sp,
                  child: ImageHeader(
                    key: ValueKey(_resolvedVideoUrl),
                    imageUrl:
                        (currentDetail?.data?.thumbnailUrl != null &&
                            currentDetail!.data!.thumbnailUrl!
                                .trim()
                                .isNotEmpty)
                        ? currentDetail.data!.thumbnailUrl!
                        : widget.ad.imageUrl,
                    videoUrl: _resolvedVideoUrl.isNotEmpty
                        ? _resolvedVideoUrl
                        : null,
                  ),
                ),
              ),
              SizedBox(height: 16.sp),
              MyAdInfoCard(ad: widget.ad, detailResponse: currentDetail),
              SizedBox(height: 12.sp),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.sp,
                  vertical: 12.sp,
                ),
                decoration: BoxDecoration(
                  color: widget.ad.status == 'pending'
                      ? AppColors.bannerColor
                      : AppColors.bannerColor1,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      widget.ad.status == 'pending'
                          ? Icons.info_outline
                          : Icons.warning_amber_rounded,
                      color: widget.ad.status == 'pending'
                          ? AppColors.orangeColor
                          : AppColors.redColor1,
                      size: 20.sp,
                    ),
                    SizedBox(width: 8.sp),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (widget.ad.status == 'rejected') ...[
                            Text(
                              widget.ad.rejectionTitle ??
                                  context.l10n.policyViolation,
                              style: AppTextStyles.title2.copyWith(
                                color: AppColors.redColor1,
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 2.sp),
                          ],
                          Text(
                            widget.ad.status == 'pending'
                                ? context.l10n.adsReviewedNotice
                                : (widget.ad.rejectionReason ??
                                      context.l10n.prohibitedItemFirearms),
                            style: AppTextStyles.descriptions.copyWith(
                              color: widget.ad.status == 'pending'
                                  ? AppColors.orangeColor
                                  : AppColors.redColor1,
                              fontSize: 12.sp,
                              fontWeight: widget.ad.status == 'pending'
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
              Container(
                decoration: BoxDecoration(
                  color: AppColors.whiteColor,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: TabBar(
                  controller: widget.tabController,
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
                  tabs: [
                    Tab(text: context.l10n.overview, height: 44),
                    Tab(text: context.l10n.details, height: 44),
                  ],
                ),
              ),
              SizedBox(height: 12.sp),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: widget.buildRejectedTabBody(
                  widget.tabController.index,
                  widget.ad,
                ),
              ),
              SizedBox(height: dynamicBottomPadding),
            ],
          ),
        ),
      ),
    );
  }
}
