import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_state.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_event.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_recommended_section.dart';

import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/image_header.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/app_bar_action.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/condition_badge.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/tab_bar_delegate.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/analytics_tab.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/overview_tab.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/details_tab.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/video_player_widget.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/photos_tab.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/bottom_sheet_option.dart';
import 'package:cell_it/core/utils/price_formatter.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_event.dart';
import 'package:cell_it/features/my_ads/presentation/pages/edit_ad_screen.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class StandardLayout extends StatelessWidget {
  final MyAdModel ad;
  final TabController tabController;
  final List<String> tabs;

  const StandardLayout({
    super.key,
    required this.ad,
    required this.tabController,
    required this.tabs,
  });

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
      case 3:
        return PhotosTab(
          key: const ValueKey('photos'),
          ad: ad,
          detailResponse: detailResponse,
        );
      default:
        return const SizedBox();
    }
  }

  void _showOptionsBottomSheet(BuildContext context) {
    final parentContext = context;
    final bloc = context.read<MyAdDetailBloc>();
    final adId = ad.id;
    AppBottomSheet.show(
      context: context,
      backgroundColor: AppColors.whiteColor,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.sp, vertical: 20.sp),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40.sp,
                      height: 4.sp,
                      decoration: BoxDecoration(
                        color: AppColors.borderDashedOutlineColor, // #D9D9D9
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 24.sp),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(sheetContext),
                        child: Image.asset(
                          AppImages.arrowleft,
                          matchTextDirection: true,
                          width: 24.sp,
                          height: 24.sp,
                        ),
                      ),
                      SizedBox(width: 16.sp),
                      Text(
                        context.l10n.options,
                        style: AppTextStyles.headerText,
                      ),
                    ],
                  ),
                  SizedBox(height: 24.sp),
                  BottomSheetOption(
                    imagePath: AppImages.editAd,
                    label: context.l10n.editAd,
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      VideoPlayerWidget.pauseAll();
                      final result =
                          await Navigator.of(
                            parentContext,
                            rootNavigator: true,
                          ).push<bool>(
                            MaterialPageRoute(
                              builder: (_) => EditAdScreen(adId: adId),
                            ),
                          );
                      VideoPlayerWidget.resumeAll();
                      if (result == true && parentContext.mounted) {
                        bloc.add(FetchMyAdDetail(adId));
                        parentContext.read<MyAdsBloc>().add(
                          GetMyAdsRequested(),
                        );
                      }
                    },
                  ),
                  // ─── HIDDEN: Promote Ad — feature not released (no backend endpoints yet). Restore by uncommenting.
                  // BottomSheetOption(
                    // imagePath: AppImages.promoteAd,
                    // label: context.l10n.promoteAd,
                    // // Promote screen is static for now — no navigation.
                    // onTap: () => Navigator.pop(context),
                  // ),
                  BottomSheetOption(
                    imagePath: AppImages.pauseAd,
                    label: context.l10n.pauseAd,
                    onTap: () {
                      Navigator.pop(context);
                      bloc.add(PauseAdEvent(adId));
                    },
                  ),
                  BottomSheetOption(
                    imagePath: AppImages.reactive,
                    label: context.l10n.reactivateAd,
                    onTap: () {
                      Navigator.pop(context);
                      bloc.add(ReactivateAdEvent(adId));
                    },
                  ),
                  BottomSheetOption(
                    imagePath: AppImages.markasSold,
                    label: context.l10n.markAsSold,
                    onTap: () {
                      Navigator.pop(context);
                      bloc.add(MarkAdSoldEvent(adId));
                    },
                  ),
                  BottomSheetOption(
                    imagePath: AppImages.deleteIcon,
                    label: context.l10n.deleteAd,
                    isDestructive: true,
                    onTap: () {
                      Navigator.pop(context);
                      bloc.add(DeleteAdEvent(adId));
                    },
                  ),
                  SizedBox(height: 20.sp),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        VideoPlayerWidget.pauseAll();
      },
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        body: BlocBuilder<MyAdDetailBloc, MyAdDetailState>(
          builder: (context, state) {
            final double bottomInset = MediaQuery.paddingOf(context).bottom;
            final double bottomBarHeight = Responsive.isTablet(context)
                ? 52.sp
                : 96.sp;
            final double dynamicBottomPadding =
                bottomBarHeight + bottomInset + 24.sp;

            MyAdDetailResponseModel? detailResponse;
            if (state is MyAdDetailLoaded) {
              detailResponse = state.detail;
            }

            final ai = detailResponse?.data?.aiAnalysis;
            final displayedTitle =
                (ai != null && ai.suggestedTitle.trim().isNotEmpty)
                ? ai.suggestedTitle.trim()
                : ad.title;

            final displayedPrice = (ai != null && ai.estimatedMarketPrice > 0)
                ? formatPrice(ai.estimatedMarketPrice)
                : ad.price;

            final displayedImageUrl =
                (detailResponse?.data?.thumbnailUrl != null &&
                    detailResponse!.data!.thumbnailUrl!.trim().isNotEmpty)
                ? detailResponse.data!.thumbnailUrl!
                : ad.imageUrl;

            return NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                // ── Sliver app bar with image ──────────────────────────────────
                SliverAppBar(
                  pinned: true,
                  backgroundColor: AppColors.whiteColor,
                  elevation: 0,
                  leading: GestureDetector(
                    onTap: () {
                      VideoPlayerWidget.pauseAll();
                      Navigator.pop(context, false);
                    },
                    child: Icon(
                      Icons.arrow_back,
                      size: 24.sp,
                      color: const Color(
                        0xFF6B7280,
                      ), // Match the subtle gray arrow from the image
                    ),
                  ),
                  actions: [
                    AppBarAction(
                      imagePath: AppImages.editAd,

                      bg: const Color(0xFFFF9500),
                      onTap: () {},
                    ),
                    SizedBox(width: 8.sp),
                    AppBarAction(
                      imagePath: AppImages.editAd,

                      bg: const Color(0xFF4C6FFF),
                      onTap: () {},
                    ),
                    SizedBox(width: 8.sp),
                    AppBarAction(
                      imagePath: AppImages.upload,

                      bg: AppColors.titleTextColor,
                      isBgSolid: true,
                      onTap: () {},
                    ),
                    SizedBox(width: 8.sp),
                    AppBarAction(
                      imagePath: AppImages.threedots,

                      bg: const Color(0xFF8B8E97),
                      isBgSolid: true,
                      onTap: () {
                        _showOptionsBottomSheet(context);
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
                      padding: EdgeInsets.fromLTRB(16.sp, 16.sp, 16.sp, 0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12.r),
                        child: SizedBox(
                          height: 220.sp,
                          child: ImageHeader(
                            imageUrl: displayedImageUrl,
                            videoUrl:
                                (detailResponse?.data?.videoUrl != null &&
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
                  // ── Price + status + title + location ──────────────────────
                  SliverToBoxAdapter(
                    child: Container(
                      color: AppColors.whiteColor,
                      padding: EdgeInsets.fromLTRB(20.sp, 16.sp, 20.sp, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Price row + badge
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  displayedPrice,
                                  style: AppTextStyles.title.copyWith(
                                    fontSize: 26.sp,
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
                          // Title
                          Text(
                            displayedTitle,
                            style: AppTextStyles.title2.copyWith(
                              color: AppColors.titleTextColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 15.sp,
                            ),
                          ),
                          SizedBox(height: 8.sp),
                          // Location row
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 14.sp,
                                color: AppColors.stepperTextColor,
                              ),
                              SizedBox(width: 3.sp),
                              Text(
                                '${ad.location}  ',
                                style: AppTextStyles.descriptions.copyWith(
                                  color: AppColors.stepperTextColor,
                                  fontWeight: FontWeight.w500,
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
                          SizedBox(height: 14.sp),
                        ],
                      ),
                    ),
                  ),

                  // ── Sticky tab bar ─────────────────────────────────────────
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: TabBarDelegate(
                      tabBar: TabBar(
                        controller: tabController,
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
                        unselectedLabelColor: AppColors.cardLightTextColor,
                        labelStyle: AppTextStyles.descriptions2.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: isLandscape ? 11.sp : 13.sp,
                        ),
                        unselectedLabelStyle: AppTextStyles.descriptions
                            .copyWith(
                              fontWeight: FontWeight.w500,
                              fontSize: isLandscape ? 11.sp : 13.sp,
                            ),
                        dividerColor: AppColors.borderOutlineColor,
                        dividerHeight: 1,
                        tabs: tabs
                            .map(
                              (t) => Tab(
                                text: t,
                                height: isLandscape ? 40.0 : 40.sp,
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),

                  // ── Tab body ───────────────────────────────────────────────
                  SliverToBoxAdapter(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: _buildTabBody(
                        tabController.index,
                        ad,
                        detailResponse,
                      ),
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.sp),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 24.sp),
                          AdRecommendedSection(adId: ad.id),
                          SizedBox(height: dynamicBottomPadding),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
