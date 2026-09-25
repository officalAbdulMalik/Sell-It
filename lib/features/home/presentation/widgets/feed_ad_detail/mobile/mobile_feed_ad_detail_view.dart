import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/features/ad_details/data/models/ad_details_model.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_details_bottom_bar.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_media_carousel.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_recommended_section.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_tabs.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/safety_tips_card.dart';
import 'package:cell_it/features/chat/presentation/bloc/create_room_bloc/create_room_bloc.dart';
import 'package:cell_it/features/chat/presentation/bloc/create_room_bloc/create_room_state.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/app_video_player.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_bloc.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_state.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_ad_detail/feed_ad_app_bar.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_ad_detail/feed_ad_error_view.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_ad_detail/feed_ad_info_card.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_ad_detail/feed_ad_seller_card.dart';

class MobileFeedAdDetailView extends StatelessWidget {
  final String id;
  final FeedItemModel? previewItem;
  final String? effectiveVideoUrl;
  final String? effectiveImageUrl;
  final int selectedTabIndex;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onShare;
  final VoidCallback onCallTapped;
  final VoidCallback onChatTapped;
  final VoidCallback onRetry;
  final Widget Function(BuildContext context, AdDetailsModel adModel)
  buildTabContent;
  final AdDetailsModel Function(FeedItemModel ad) toAdDetailsModel;

  const MobileFeedAdDetailView({
    super.key,
    required this.id,
    this.previewItem,
    required this.effectiveVideoUrl,
    required this.effectiveImageUrl,
    required this.selectedTabIndex,
    required this.onTabChanged,
    required this.onShare,
    required this.onCallTapped,
    required this.onChatTapped,
    required this.onRetry,
    required this.buildTabContent,
    required this.toAdDetailsModel,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasVideo =
        effectiveVideoUrl != null && effectiveVideoUrl!.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: FeedAdAppBar(
        adId: id,
        previewItem: previewItem,
        onShare: onShare,
      ),
      bottomNavigationBar: BlocBuilder<CreateRoomBloc, CreateRoomState>(
        builder: (context, state) {
          return AdDetailsBottomBar(
            isChatLoading: state is CreateRoomLoading,
            onChatTapped: onChatTapped,
            onCallTapped: onCallTapped,
          );
        },
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Video player — stable above the BlocBuilder
          Padding(
            padding: EdgeInsets.fromLTRB(16.sp, 16.sp, 16.sp, 0),
            child: hasVideo
                ? AppVideoPlayer(
                    key: const ValueKey('feed_ad_video_player'),
                    videoUrl: effectiveVideoUrl,
                    coverImageUrl: effectiveImageUrl,
                    height: 240.sp,
                    autoPlay: true,
                  )
                : effectiveImageUrl != null && effectiveImageUrl!.isNotEmpty
                ? AdMediaCarousel(imageUrl: effectiveImageUrl!)
                : Shimmer.fromColors(
                    baseColor: Colors.grey[300]!,
                    highlightColor: Colors.grey[100]!,
                    child: Container(
                      height: 240.sp,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                  ),
          ),

          // Content below rebuilds freely on state change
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
                  return _buildContentBelow(context, state);
                }
                return _buildShimmerSkeleton();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentBelow(BuildContext context, FeedAdLoaded state) {
    final ad = state.ad;
    final adModel = toAdDetailsModel(ad);

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (ad.videoUrl == null || ad.videoUrl!.isEmpty)
            AdMediaCarousel(imageUrl: ad.firstImage),
          if (ad.videoUrl == null || ad.videoUrl!.isEmpty)
            SizedBox(height: 16.sp),
          FeedAdInfoCard(ad: ad, seller: state.seller),
          SizedBox(height: 16.sp),
          AdTabs(selectedIndex: selectedTabIndex, onTabChanged: onTabChanged),
          SizedBox(height: 10.sp),
          buildTabContent(context, adModel),
          if (selectedTabIndex == 0) ...[
            SizedBox(height: 10.sp),
            FeedAdSellerCard(
              seller: state.seller,
              adId: ad.id,
              adStatus: ad.status,
            ),
            SizedBox(height: 10.sp),
            SafetyTipsCard(reportedUserId: state.seller.sellerId),
          ],
          SizedBox(height: 24.sp),
          AdRecommendedSection(adId: ad.id),
          SizedBox(height: 100.sp),
        ],
      ),
    );
  }

  Widget _buildShimmerSkeleton() {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.sp, 20.sp, 16.sp, 16.sp),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 30.sp,
              width: 200.sp,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            SizedBox(height: 12.sp),
            Container(
              height: 20.sp,
              width: 120.sp,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            SizedBox(height: 24.sp),
            Container(
              height: 16.sp,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            SizedBox(height: 8.sp),
            Container(
              height: 16.sp,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            SizedBox(height: 8.sp),
            Container(
              height: 16.sp,
              width: 250.sp,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
