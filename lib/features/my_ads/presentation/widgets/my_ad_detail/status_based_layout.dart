import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_event.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_state.dart';
import 'package:cell_it/core/utils/price_formatter.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_recommended_section.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_event.dart';
import 'package:cell_it/features/my_ads/presentation/pages/edit_ad_screen.dart';

import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/image_header.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/app_bar_action.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/condition_badge.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/rejected_overview_tab.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/details_tab.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/photos_tab.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/video_player_widget.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class StatusBasedLayout extends StatelessWidget {
  final MyAdModel ad;
  final TabController tabController;

  const StatusBasedLayout({
    super.key,
    required this.ad,
    required this.tabController,
  });

  Widget _buildRejectedTabBody(int index, MyAdModel ad) {
    switch (index) {
      case 0:
        return RejectedOverviewTab(key: const ValueKey('overview_rej'), ad: ad);
      case 1:
        return DetailsTab(key: const ValueKey('details_rej'), ad: ad);
      case 2:
        return PhotosTab(key: const ValueKey('photos_rej'), ad: ad);
      default:
        return const SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        VideoPlayerWidget.pauseAll();
      },
      child: Scaffold(
        backgroundColor: AppColors.bgColor, // #F8FAFC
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

              bg: AppColors.containercolor, // #D5E9FF
              isBgSolid: true,
              onTap: () async {
                VideoPlayerWidget.pauseAll();
                final result = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(builder: (_) => EditAdScreen(adId: ad.id)),
                );
                VideoPlayerWidget.resumeAll();
                if (result == true && context.mounted) {
                  context.read<MyAdDetailBloc>().add(FetchMyAdDetail(ad.id));
                  context.read<MyAdsBloc>().add(GetMyAdsRequested());
                }
              },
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

            return ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 8.sp),
              children: [
                // 1. Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: SizedBox(
                    height: 220.sp,
                    child: ImageHeader(
                      imageUrl: displayedImageUrl,
                      videoUrl:
                          (detailResponse?.data?.videoUrl != null &&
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
                              displayedPrice,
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
                        displayedTitle,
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
                                ad.rejectionTitle ??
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
                              ad.status == 'pending'
                                  ? context.l10n.adsReviewedNotice
                                  : (ad.rejectionReason ??
                                        context.l10n.prohibitedItemFirearms),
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
                    controller: tabController,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    padding: EdgeInsets.zero,
                    labelPadding: EdgeInsets.symmetric(horizontal: 16.sp),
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
                      Tab(text: context.l10n.photos, height: 44),
                    ],
                  ),
                ),
                SizedBox(height: 12.sp),

                // 5. Tab Body
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: _buildRejectedTabBody(tabController.index, ad),
                ),
                SizedBox(height: 24.sp),
                AdRecommendedSection(adId: ad.id),
                SizedBox(height: dynamicBottomPadding),
              ],
            );
          },
        ),
      ),
    );
  }
}
