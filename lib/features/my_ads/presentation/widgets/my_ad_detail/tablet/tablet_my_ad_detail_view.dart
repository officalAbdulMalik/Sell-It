import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/seller_profile_card.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_state.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/app_bar_action.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/image_header.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/video_player_widget.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/my_ad_info_card.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/my_ad_tablet_options_menu.dart';
import 'package:cell_it/features/my_ads/presentation/utils/my_ads_l10n.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class TabletMyAdDetailView extends StatefulWidget {
  final MyAdModel ad;
  final TabController tabController;
  final List<String> tabs;
  final VoidCallback? onBackTap;
  final VoidCallback onNavigateToEdit;
  final VoidCallback onPromote;
  final VoidCallback onShare;
  final VoidCallback onPause;
  final VoidCallback onReactivate;
  final VoidCallback onMarkSold;
  final VoidCallback onDelete;
  final String Function(String? isoString) formatDate;
  final Widget Function(
    int index,
    MyAdModel ad,
    MyAdDetailResponseModel? detailResponse,
  )
  buildTabBody;
  final Widget Function(int index, MyAdModel ad) buildRejectedTabBody;

  const TabletMyAdDetailView({
    super.key,
    required this.ad,
    required this.tabController,
    required this.tabs,
    this.onBackTap,
    required this.onNavigateToEdit,
    required this.onPromote,
    required this.onShare,
    required this.onPause,
    required this.onReactivate,
    required this.onMarkSold,
    required this.onDelete,
    required this.formatDate,
    required this.buildTabBody,
    required this.buildRejectedTabBody,
  });

  @override
  State<TabletMyAdDetailView> createState() => _TabletMyAdDetailViewState();
}

class _TabletMyAdDetailViewState extends State<TabletMyAdDetailView> {
  /// Cached resolved video URL, updated only when the detail response provides
  /// a genuinely different URL to prevent VideoPlayerWidget teardown.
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

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        VideoPlayerWidget.pauseAll();
      },
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: AppBar(
          backgroundColor: AppColors.whiteColor,
          elevation: 0,
          leading: IconButton(
            icon: Image.asset(
              AppImages.arrowleft,
              matchTextDirection: true,
              height: 24.sp,
              width: 24.sp,
            ),
            onPressed: () {
              VideoPlayerWidget.pauseAll();
              if (widget.onBackTap != null) {
                widget.onBackTap!();
              } else if (Navigator.canPop(context)) {
                Navigator.pop(context, false);
              }
            },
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
            Builder(
              builder: (buttonCtx) {
                return AppBarAction(
                  imagePath: AppImages.threedots,
                  bg: AppColors.cardLightTextColor,
                  isBgSolid: true,
                  onTap: () {
                    MyAdTabletOptionsMenu.show(
                      context: context,
                      buttonContext: buttonCtx,
                      onEdit: widget.onNavigateToEdit,
                      onPromote: widget.onPromote,
                      onPause: widget.onPause,
                      onReactivate: widget.onReactivate,
                      onMarkSold: widget.onMarkSold,
                      onDelete: widget.onDelete,
                    );
                  },
                );
              },
            ),
            SizedBox(width: 8.sp),
          ],
        ),
        body: BlocListener<MyAdDetailBloc, MyAdDetailState>(
          listener: (context, state) => _onBlocState(state),
          child: _buildTabletBody(context, currentDetail),
        ),
      ),
    );
  }

  Widget _buildTabletBody(
    BuildContext context,
    MyAdDetailResponseModel? currentDetail,
  ) {
    final ad = widget.ad;
    final isRejectedOrPending =
        ad.status == 'rejected' || ad.status == 'pending';
    final double bottomInset = MediaQuery.paddingOf(context).bottom;
    final double dynamicBottomPadding = 52.sp + bottomInset + 24.sp;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(10.sp, 10.sp, 10.sp, dynamicBottomPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Header lives OUTSIDE BlocBuilder
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: SizedBox(
                    height: 280.sp,
                    width: double.infinity,
                    child: ImageHeader(
                      key: ValueKey(_resolvedVideoUrl),
                      imageUrl:
                          (currentDetail?.data?.thumbnailUrl != null &&
                              currentDetail!.data!.thumbnailUrl!
                                  .trim()
                                  .isNotEmpty)
                          ? currentDetail.data!.thumbnailUrl!
                          : ad.imageUrl,
                      videoUrl: _resolvedVideoUrl.isNotEmpty
                          ? _resolvedVideoUrl
                          : null,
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
                SizedBox(height: 12.sp),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: isRejectedOrPending
                      ? widget.buildRejectedTabBody(
                          widget.tabController.index,
                          ad,
                        )
                      : widget.buildTabBody(
                          widget.tabController.index,
                          ad,
                          currentDetail,
                        ),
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
                MyAdInfoCard(
                  ad: ad,
                  detailResponse: currentDetail,
                  isTablet: true,
                ),
                SizedBox(height: 10.sp),
                SellerProfileCard(
                  userName:
                      currentDetail?.data?.user?.name ??
                      context.l10n.unknownUser,
                  memberSince: widget.formatDate(
                    currentDetail?.data?.user?.createdAt,
                  ),
                  listingCount: currentDetail?.data?.user?.adsCount ?? 0,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
