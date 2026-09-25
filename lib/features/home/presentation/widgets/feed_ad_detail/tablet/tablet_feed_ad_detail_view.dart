import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/features/ad_details/data/models/ad_details_model.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_media_carousel.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_recommended_section.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_tabs.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/safety_tips_card.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/app_video_player.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_bloc.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_state.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_ad_detail/feed_ad_error_view.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_ad_detail/feed_ad_info_card.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_ad_detail/feed_ad_seller_card.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_ad_detail/feed_ad_tablet_action_buttons.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_ad_detail/feed_ad_tablet_header.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_ad_detail/feed_ad_tablet_share_bar.dart';

class TabletFeedAdDetailView extends StatelessWidget {
  final String id;
  final FeedItemModel? previewItem;
  final int selectedTabIndex;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onCallTapped;
  final VoidCallback onChatTapped;
  final VoidCallback onRetry;
  final Widget Function(BuildContext context, AdDetailsModel adModel)
      buildTabContent;
  final AdDetailsModel Function(FeedItemModel ad) toAdDetailsModel;

  const TabletFeedAdDetailView({
    super.key,
    required this.id,
    this.previewItem,
    required this.selectedTabIndex,
    required this.onTabChanged,
    required this.onCallTapped,
    required this.onChatTapped,
    required this.onRetry,
    required this.buildTabContent,
    required this.toAdDetailsModel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.bgColor,
      child: Column(
        children: [
          const SafeArea(bottom: false, child: FeedAdTabletHeader()),
          Expanded(
            child: BlocBuilder<FeedAdBloc, FeedAdState>(
              builder: (context, state) {
                if (state is FeedAdError) {
                  return FeedAdErrorView(
                    message: state.message,
                    onRetry: onRetry,
                  );
                }
                if (state is FeedAdLoaded) {
                  return _buildTabletContent(context, state);
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabletContent(BuildContext context, FeedAdLoaded state) {
    final ad = state.ad;
    final adModel = toAdDetailsModel(ad);

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 16.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: Icon(
                    Icons.arrow_back,
                    size: 22.sp,
                    color: AppColors.blackTextColor,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
                FeedAdTabletShareBar(ad: ad, previewItem: previewItem),
              ],
            ),
            SizedBox(height: 12.sp),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (ad.videoUrl != null && ad.videoUrl!.isNotEmpty)
                        AppVideoPlayer(
                          key: const ValueKey('feed_ad_video_player_tablet'),
                          videoUrl: ad.videoUrl,
                          coverImageUrl: ad.firstImage,
                          height: 280.sp,
                          autoPlay: true,
                        )
                      else
                        AdMediaCarousel(imageUrl: ad.firstImage),
                      SizedBox(height: 14.sp),
                      AdTabs(
                        selectedIndex: selectedTabIndex,
                        onTabChanged: onTabChanged,
                      ),
                      SizedBox(height: 14.sp),
                      buildTabContent(context, adModel),
                      if (selectedTabIndex == 0) ...[
                        SizedBox(height: 14.sp),
                        SafetyTipsCard(
                          reportedUserId: state.seller.sellerId,
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(width: 16.sp),
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FeedAdInfoCard(ad: ad, seller: state.seller),
                      SizedBox(height: 14.sp),
                      FeedAdSellerCard(
                        seller: state.seller,
                        adId: ad.id,
                        adStatus: ad.status,
                      ),
                      SizedBox(height: 16.sp),
                      FeedAdTabletActionButtons(
                        onCallTapped: onCallTapped,
                        onChatTapped: onChatTapped,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 24.sp),
            AdRecommendedSection(adId: ad.id),
            SizedBox(height: 40.sp),
          ],
        ),
      ),
    );
  }
}
