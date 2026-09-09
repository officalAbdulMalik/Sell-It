import 'dart:developer';
import 'package:cell_it/core/widgets/bottom_sheets/map_action_bottom_sheet.dart';
import 'package:cell_it/core/utils/auth_gate.dart';

import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/ad_details/data/models/ad_details_model.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/app_video_player.dart';
import 'package:cell_it/features/profile/presentation/screens/public_profile_screen.dart';
import 'package:cell_it/core/di/injection_container.dart' as di;
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_event.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_description.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_details_bottom_bar.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_details_section.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_media_carousel.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_tabs.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/safety_tips_card.dart';
import 'package:cell_it/features/ad_details/presentation/bloc/recommended_ads_bloc/recommended_ads_bloc.dart';
import 'package:cell_it/features/ad_details/presentation/bloc/recommended_ads_bloc/recommended_ads_event.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_recommended_section.dart';
import 'package:cell_it/features/chat/presentation/bloc/create_room_bloc/create_room_bloc.dart';
import 'package:cell_it/features/chat/presentation/bloc/create_room_bloc/create_room_event.dart';
import 'package:cell_it/features/chat/presentation/bloc/create_room_bloc/create_room_state.dart';
import 'package:cell_it/features/chat/presentation/pages/conversation_screen.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_bloc.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_event.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_state.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_event.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_state.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/share_helper.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/features/home/presentation/widgets/home_top_bar.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/home/presentation/widgets/tablet_navigation_bar.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/features/navigation/presentation/pages/main_navigation_screen.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';

class FeedAdDetailScreen extends StatelessWidget {
  final String id;
  final FeedItemModel? previewItem;

  const FeedAdDetailScreen({super.key, required this.id, this.previewItem});

  @override
  Widget build(BuildContext context) {
    return FeedAdDetailView(id: id, previewItem: previewItem);
  }
}

class FeedAdDetailView extends StatefulWidget {
  final String id;
  final FeedItemModel? previewItem;

  const FeedAdDetailView({super.key, required this.id, this.previewItem});

  @override
  State<FeedAdDetailView> createState() => _FeedAdDetailViewState();
}

class _FeedAdDetailViewState extends State<FeedAdDetailView> {
  int _selectedTabIndex = 0;

  /// Optimistic video controller — created immediately from previewItem.videoUrl
  /// so the video starts buffering before the API responds. The same controller
  /// is handed to AppVideoPlayer in both the loading and loaded states, so
  /// playback never restarts or flickers on the bloc state transition.
  VideoPlayerController? _optimisticController;

  @override
  void initState() {
    super.initState();
    context.read<FeedAdBloc>().add(FeedAdFetchRequested(widget.id));
    context.read<RecommendedAdsBloc>().add(FetchRecommendedAds(widget.id));
    _initOptimisticVideo();
  }

  Future<void> _initOptimisticVideo() async {
    final videoUrl = widget.previewItem?.videoUrl;
    if (videoUrl == null || videoUrl.isEmpty) return;
    try {
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(ApiUrl.resolveUrl(videoUrl)),
      );
      await controller.initialize();
      if (!mounted) {
        controller.dispose();
        return;
      }
      await controller.setVolume(1.0);
      await controller.play();
      setState(() => _optimisticController = controller);
    } catch (_) {
      // Silently ignore — AppVideoPlayer will fall back to its own init.
    }
  }

  @override
  void dispose() {
    _optimisticController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    log('feed specific screen');
    final isTablet = Responsive.isTablet(context);

    return BlocListener<CreateRoomBloc, CreateRoomState>(
      listener: (context, state) {
        if (state is CreateRoomSuccess) {
          final feedState = context.read<FeedAdBloc>().state;
          String sellerName = 'Seller';
          String? otherUserId;
          if (feedState is FeedAdLoaded) {
            sellerName = feedState.ad.user.name;
            otherUserId = feedState.ad.user.id;
          }

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;
            Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute(
                builder: (_) => ConversationScreen(
                  adId: state.adId,
                  sellerName: sellerName,
                  roomId: state.roomId,
                  otherUserId: otherUserId,
                ),
              ),
            );
          });
        } else if (state is CreateRoomFailure) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          });
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: isTablet ? null : _buildAppBar(),
        bottomNavigationBar: isTablet
            ? null
            : BlocBuilder<CreateRoomBloc, CreateRoomState>(
                builder: (context, state) {
                  return AdDetailsBottomBar(
                    isChatLoading: state is CreateRoomLoading,
                    onChatTapped: () => _onChatTapped(context),
                    onCallTapped: _onCallTapped,
                  );
                },
              ),
        body: BlocBuilder<FeedAdBloc, FeedAdState>(
          builder: (context, state) {
            if (state is FeedAdLoading || state is FeedAdInitial) {
              return _buildLoadingOrPreview();
            }
            if (state is FeedAdError) {
              return _buildError(context, state.message);
            }
            if (state is FeedAdLoaded) {
              if (isTablet) {
                return _buildTabletLayout(context, state);
              }
              return _buildContent(context, state);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  // ── App Bar ────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.bgColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: Padding(
        padding: EdgeInsets.only(left: 16.sp),
        child: IconButton(
          icon: Image.asset(AppImages.arrowleft, width: 24.sp, height: 24.sp),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      actions: [
        Builder(
          builder: (innerContext) => GestureDetector(
            onTap: () {
              final state = innerContext.read<FeedAdBloc>().state;
              FeedItemModel? ad = widget.previewItem;
              if (state is FeedAdLoaded) {
                ad = state.ad;
              }
              if (ad != null) {
                _handleShare(innerContext, ad);
              }
            },
            child: Container(
              height: 34.sp,
              width: 34.sp,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(17.r),
                color: AppColors.containerColor,
              ),
              child: Center(
                child: Image.asset(
                  AppImages.share,
                  height: 13.sp,
                  width: 13.sp,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: 7.sp),
        BlocBuilder<FavoriteBloc, FavoriteState>(
          builder: (context, favState) {
            final isFav = favState.isFavorite(widget.id);
            return GestureDetector(
              onTap: () {
                AuthGate.check(context, () {
                  final state = context.read<FeedAdBloc>().state;
                  final item = (state is FeedAdLoaded)
                      ? state.ad
                      : widget.previewItem;
                  context.read<FavoriteBloc>().add(
                    ToggleFavorite(widget.id, optimisticItem: item),
                  );
                });
              },
              child: Container(
                height: 34.sp,
                width: 34.sp,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(17.r),
                  color: AppColors.stepperTextColor.withValues(alpha: 0.18),
                  border: Border.all(
                    color: AppColors.stepperTextColor.withValues(alpha: 0.30),
                  ),
                ),
                child: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: AppColors.stepperTextColor,
                  size: 13.sp,
                ),
              ),
            );
          },
        ),
        SizedBox(width: 12.sp),
      ],
    );
  }

  void _handleShare(BuildContext context, FeedItemModel ad) async {
    final condition = ad.aiAnalysis.detectedCondition.isNotEmpty
        ? ad.aiAnalysis.detectedCondition
        : 'Used';

    final deepLink = 'https://cell-it-7ba63.web.app/ad/${ad.id}';
    final text =
        '📱 Check out this listing on Cell It!\n\n'
        '🔥 Item: ${ad.displayTitle}\n'
        '💰 Price: ${ad.displayPrice}\n'
        '✨ Condition: $condition\n\n'
        'Tap the link below to view it in the app:\n'
        '$deepLink\n\n'
        'Or download the Cell It app from the App Store or Google Play to view more details and contact the seller!';

    final box = context.findRenderObject() as RenderBox?;
    Rect? origin;
    if (box != null &&
        box.hasSize &&
        box.size.width > 0 &&
        box.size.height > 0) {
      origin = box.localToGlobal(Offset.zero) & box.size;
    }

    await ShareHelper.shareAd(
      context: context,
      imageUrl: ad.firstImage,
      text: text,
      sharePositionOrigin: origin,
    );
  }

  // ── Loading / Preview ──────────────────────────────────────────────────────

  Widget _buildLoadingOrPreview() {
    final hasOptimisticVideo = _optimisticController != null;
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 16.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasOptimisticVideo)
            // Video is already buffering/playing — show it immediately.
            AppVideoPlayer(
              key: const ValueKey('optimistic_video'),
              videoUrl: widget.previewItem!.videoUrl,
              externalController: _optimisticController,
              height: 240.sp,
              autoPlay: true,
            )
          else
            // No video ready yet — show a shimmer skeleton for the video slot.
            Shimmer.fromColors(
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
          SizedBox(height: 20.sp),
          Shimmer.fromColors(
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
        ],
      ),
    );
  }

  // ── Loaded content ─────────────────────────────────────────────────────────

  Widget _buildContent(BuildContext context, FeedAdLoaded state) {
    final ad = state.ad;
    final adModel = _toAdDetailsModel(ad);

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 16.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Media carousel or Video Player
          if (ad.videoUrl != null && ad.videoUrl!.isNotEmpty)
            AppVideoPlayer(
              key: const ValueKey('detail_video'),
              videoUrl: ad.videoUrl,
              // Reuse the optimistic controller if it's already running so the
              // video doesn't restart when the bloc transitions to loaded.
              externalController: _optimisticController,
              height: 240.sp,
              autoPlay: _optimisticController == null,
            )
          else
            AdMediaCarousel(imageUrl: ad.firstImage),
          SizedBox(height: 16.sp),

          // Price + title + seller info
          _InfoCard(ad: ad, seller: state.seller),
          SizedBox(height: 16.sp),

          // Tabs
          AdTabs(
            selectedIndex: _selectedTabIndex,
            onTabChanged: (i) => setState(() => _selectedTabIndex = i),
          ),
          SizedBox(height: 10.sp),

          // Tab content
          _buildTabContent(context, adModel),

          // Seller card & safety tips (only on Overview tab)
          if (_selectedTabIndex == 0) ...[
            SizedBox(height: 10.sp),
            _SellerCard(seller: state.seller, adId: ad.id, adStatus: ad.status),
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

  Widget _buildTabletLayout(BuildContext context, FeedAdLoaded state) {
    final ad = state.ad;
    final adModel = _toAdDetailsModel(ad);

    return Container(
      width: double.infinity,
      color: AppColors.bgColor,
      child: Column(
        children: [
          SafeArea(bottom: false, child: _TabletHeader()),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.sp,
                  vertical: 16.sp,
                ),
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
                        _buildShareAndFavTablet(context, ad),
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
                              if (ad.videoUrl != null &&
                                  ad.videoUrl!.isNotEmpty)
                                AppVideoPlayer(
                                  key: const ValueKey('detail_video_tablet'),
                                  videoUrl: ad.videoUrl,
                                  externalController: _optimisticController,
                                  height: 280.sp,
                                  autoPlay: _optimisticController == null,
                                )
                              else
                                AdMediaCarousel(imageUrl: ad.firstImage),
                              SizedBox(height: 14.sp),
                              AdTabs(
                                selectedIndex: _selectedTabIndex,
                                onTabChanged: (i) =>
                                    setState(() => _selectedTabIndex = i),
                              ),
                              SizedBox(height: 14.sp),
                              _buildTabContent(context, adModel),
                              if (_selectedTabIndex == 0) ...[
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
                              _InfoCard(ad: ad, seller: state.seller),
                              SizedBox(height: 14.sp),
                              _SellerCard(
                                seller: state.seller,
                                adId: ad.id,
                                adStatus: ad.status,
                              ),
                              SizedBox(height: 16.sp),
                              _buildTabletActionButtons(context, ad),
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShareAndFavTablet(BuildContext context, ad) {
    final condition = ad.aiAnalysis.detectedCondition.isNotEmpty
        ? ad.aiAnalysis.detectedCondition
        : 'Used';
    final deepLink = 'cellit://ad/${ad.id}';
    final shareText =
        '📱 Check out this listing on Cell It!\n\n'
        '🔥 Item: ${ad.displayTitle}\n'
        '💰 Price: ${ad.displayPrice}\n'
        '✨ Condition: $condition\n\n'
        'Tap the link to view: $deepLink';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. Copy Link
        GestureDetector(
          onTap: () {
            Clipboard.setData(ClipboardData(text: deepLink));
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Link copied to clipboard!'),
                duration: Duration(seconds: 2),
              ),
            );
          },
          child: Container(
            width: 32.sp,
            height: 32.sp,
            decoration: const BoxDecoration(
              color: Color(0xFFEFF4FF),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.link_rounded,
              size: 17.sp,
              color: const Color(0xFF3B82F6),
            ),
          ),
        ),
        SizedBox(width: 7.sp),

        // 2. WhatsApp
        GestureDetector(
          onTap: () async {
            final uri = Uri.parse(
              'whatsapp://send?text=${Uri.encodeComponent(shareText)}',
            );
            final fallbackUri = Uri.parse(
              'https://api.whatsapp.com/send?text=${Uri.encodeComponent(shareText)}',
            );
            try {
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              } else if (await canLaunchUrl(fallbackUri)) {
                await launchUrl(
                  fallbackUri,
                  mode: LaunchMode.externalApplication,
                );
              }
            } catch (_) {}
          },
          child: Container(
            width: 32.sp,
            height: 32.sp,
            decoration: const BoxDecoration(
              color: Color(0xFF25D366),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.chat_bubble_rounded,
              size: 15.sp,
              color: Colors.white,
            ),
          ),
        ),
        SizedBox(width: 7.sp),

        // 3. Facebook
        GestureDetector(
          onTap: () async {
            final uri = Uri.parse(
              'https://www.facebook.com/sharer/sharer.php?u=${Uri.encodeComponent(deepLink)}',
            );
            try {
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            } catch (_) {}
          },
          child: Container(
            width: 32.sp,
            height: 32.sp,
            decoration: const BoxDecoration(
              color: Color(0xFF1877F2),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              'f',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                fontFamily: 'Roboto',
              ),
            ),
          ),
        ),
        SizedBox(width: 7.sp),

        // 4. X (Twitter)
        GestureDetector(
          onTap: () async {
            final uri = Uri.parse(
              'https://twitter.com/intent/tweet?text=${Uri.encodeComponent(shareText)}',
            );
            try {
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            } catch (_) {}
          },
          child: Container(
            width: 32.sp,
            height: 32.sp,
            decoration: const BoxDecoration(
              color: Colors.black,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '𝕏',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        SizedBox(width: 7.sp),

        // 5. Email
        GestureDetector(
          onTap: () async {
            final uri = Uri.parse(
              'mailto:?subject=${Uri.encodeComponent('Check out this listing on Cell It: ${ad.displayTitle}')}&body=${Uri.encodeComponent(shareText)}',
            );
            try {
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri);
              }
            } catch (_) {}
          },
          child: Container(
            width: 32.sp,
            height: 32.sp,
            decoration: const BoxDecoration(
              color: Color(0xFFE2E8F0),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.mail_outline_rounded,
              size: 15.sp,
              color: const Color(0xFF1E293B),
            ),
          ),
        ),
        SizedBox(width: 7.sp),

        // 6. Native Share / Close
        Builder(
          builder: (shareContext) => GestureDetector(
            onTap: () {
              final box = shareContext.findRenderObject() as RenderBox?;
              Rect? origin;
              if (box != null && box.hasSize) {
                origin = box.localToGlobal(Offset.zero) & box.size;
              }
              ShareHelper.shareAd(
                context: shareContext,
                imageUrl: ad.firstImage,
                text: shareText,
                sharePositionOrigin: origin,
              );
            },
            child: Container(
              width: 32.sp,
              height: 32.sp,
              decoration: const BoxDecoration(
                color: Color(0xFF0F172A),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.close_rounded,
                size: 15.sp,
                color: Colors.white,
              ),
            ),
          ),
        ),
        SizedBox(width: 7.sp),

        // 7. Favorite Heart
        BlocBuilder<FavoriteBloc, FavoriteState>(
          builder: (context, favState) {
            final isFav = favState.isFavorite(widget.id);
            return GestureDetector(
              onTap: () {
                AuthGate.check(context, () {
                  final state = context.read<FeedAdBloc>().state;
                  final item = (state is FeedAdLoaded)
                      ? state.ad
                      : widget.previewItem;
                  context.read<FavoriteBloc>().add(
                    ToggleFavorite(widget.id, optimisticItem: item),
                  );
                });
              },
              child: Container(
                width: 32.sp,
                height: 32.sp,
                decoration: const BoxDecoration(
                  color: Color(0xFFE0E7FF),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: const Color(0xFF6366F1),
                  size: 16.sp,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTabletActionButtons(BuildContext context, ad) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 48.sp,
          child: ElevatedButton.icon(
            onPressed: () => _onCallTapped(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.blackTextColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            icon: Icon(Icons.phone_outlined, color: Colors.white, size: 18.sp),
            label: Text(
              'Show phone number',
              style: AppTextStyles.buttonText4.copyWith(
                color: Colors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        SizedBox(height: 12.sp),
        SizedBox(
          width: double.infinity,
          height: 48.sp,
          child: BlocBuilder<CreateRoomBloc, CreateRoomState>(
            builder: (context, chatState) {
              final isChatLoading = chatState is CreateRoomLoading;
              return ElevatedButton.icon(
                onPressed: isChatLoading ? null : () => _onChatTapped(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                icon: isChatLoading
                    ? const ThreeDotLoading()
                    : Icon(
                        Icons.chat_bubble_outline,
                        color: Colors.white,
                        size: 18.sp,
                      ),
                label: Text(
                  'Chat',
                  style: AppTextStyles.buttonText4.copyWith(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTabContent(BuildContext context, AdDetailsModel adModel) {
    switch (_selectedTabIndex) {
      case 0:
        return AdDescription(data: adModel);
      case 1:
        return AdDetailsSection(data: adModel);
      default:
        return AdDescription(data: adModel);
    }
  }

  // ── Error ──────────────────────────────────────────────────────────────────

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.sp),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 52.sp,
              color: AppColors.redColor1,
            ),
            SizedBox(height: 12.sp),
            Text('Failed to load ad', style: AppTextStyles.title2),
            SizedBox(height: 6.sp),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.descriptions.copyWith(
                color: AppColors.cardLightTextColor,
              ),
            ),
            SizedBox(height: 20.sp),
            ElevatedButton.icon(
              onPressed: () => context.read<FeedAdBloc>().add(
                FeedAdFetchRequested(widget.id),
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.stepperTextColor,
                foregroundColor: AppColors.whiteColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onChatTapped(BuildContext context) {
    AuthGate.check(context, () {
      context.read<CreateRoomBloc>().add(CreateRoomRequested(adId: widget.id));
    });
  }

  String _getSellerPhoneNumber() {
    final state = context.read<FeedAdBloc>().state;
    String? phoneNumber;
    if (state is FeedAdLoaded) {
      phoneNumber = state.ad.user.phone;
      if (phoneNumber == null || phoneNumber.trim().isEmpty) {
        for (final f in state.ad.additionalFields) {
          final label = f.label.toLowerCase();
          if (label.contains('phone') ||
              label.contains('mobile') ||
              label.contains('contact') ||
              label.contains('call')) {
            phoneNumber = f.value;
            break;
          }
        }
      }
    }
    return (phoneNumber != null && phoneNumber.trim().isNotEmpty)
        ? phoneNumber
        : '+92 300 1234567';
  }

  Future<void> _onCallTapped() async {
    AuthGate.check(context, () async {
      final phoneNumber = _getSellerPhoneNumber();
      final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
      final Uri phoneUri = Uri(scheme: 'tel', path: cleanNumber);

      try {
        if (await canLaunchUrl(phoneUri)) {
          await launchUrl(phoneUri, mode: LaunchMode.externalApplication);
        } else {
          await launchUrl(phoneUri);
        }
      } catch (_) {}
    });
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Widget _imagePlaceholder({required double height}) => Container(
    height: height,
    width: double.infinity,
    decoration: BoxDecoration(
      color: AppColors.borderOutlineColor,
      borderRadius: BorderRadius.circular(16.r),
    ),
    child: Center(
      child: Icon(
        Icons.image_outlined,
        size: 40.sp,
        color: AppColors.cardLightTextColor,
      ),
    ),
  );

  /// Converts FeedItemModel to a real AdDetailsModel so typed widgets work.
  AdDetailsModel _toAdDetailsModel(FeedItemModel ad) => AdDetailsModel(
    assessmentId: ad.id,
    suggestedTitle: ad.aiAnalysis.suggestedTitle,
    brand: ad.aiAnalysis.brand,
    model: ad.aiAnalysis.model,
    detectedCondition: ad.aiAnalysis.detectedCondition,
    estimatedMarketPrice: ad.aiAnalysis.estimatedMarketPrice,
    category: ad.aiAnalysis.category,
    description: ad.aiAnalysis.description,
    year: '',
    processor: '',
    memory: '',
    storage: '',
    // Brand/Model already show as dedicated fields above — drop them here so
    // they don't also repeat in the free-form attributes list. Both
    // ad.aiAnalysis.additionalFields and ad.additionalFields come from the
    // same `attributes` array under the listing schema, so only one is used.
    additionalFields: ad.additionalFields
        .where(
          (f) =>
              f.label.toLowerCase() != 'brand' &&
              f.label.toLowerCase() != 'model',
        )
        .toList(),
    extractedImages: ad.extractedImages,
    status: ad.status,
    createdAt: ad.createdAt,
    updatedAt: ad.createdAt,
  );
}

// ── Info card with real seller data ──────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  final FeedItemModel ad;
  final FeedAdSeller seller;

  const _InfoCard({required this.ad, required this.seller});

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    DateTime createdAtDate = DateTime.tryParse(ad.createdAt) ?? DateTime.now();
    String timeAgoText = DateFormat('dd MMM, yyyy').format(createdAtDate);

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: isTablet ? 16.sp : 13.sp,
        horizontal: isTablet ? 16.sp : 12.sp,
      ),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.whiteColor.withValues(alpha: 0.7)),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  ad.displayPrice,
                  style: AppTextStyles.title.copyWith(
                    fontSize: isTablet ? 24.sp : 29.sp,
                    color: AppColors.blackTextColor,
                  ),
                ),
              ),
              if (ad.aiAnalysis.detectedCondition.isNotEmpty)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isTablet ? 10.sp : 6.5.sp,
                    vertical: isTablet ? 5.sp : 4.5.sp,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.stepperTextColor,
                    borderRadius: BorderRadius.circular(999.r),
                  ),
                  child: Text(
                    ad.aiAnalysis.detectedCondition
                        .split(' ')
                        .first
                        .toUpperCase(),
                    style: AppTextStyles.cardText1.copyWith(
                      fontSize: isTablet ? 11.sp : 8.sp,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: isTablet ? 8.sp : 5.sp),
          Text(
            ad.displayTitle,
            style: AppTextStyles.title2.copyWith(
              fontSize: isTablet ? 16.sp : 12.sp,
            ),
          ),
          SizedBox(height: isTablet ? 8.sp : 5.sp),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    AppBottomSheet.show(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) =>
                          MapActionBottomSheet(location: ad.location),
                    );
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    children: [
                      Image.asset(
                        AppImages.locationIcon,
                        height: isTablet ? 16.sp : 15.sp,
                        width: isTablet ? 16.sp : 15.sp,
                      ),
                      SizedBox(width: isTablet ? 5.sp : 3.sp),
                      Flexible(
                        child: Text(
                          ad.location,
                          style: AppTextStyles.cardText.copyWith(
                            fontSize: isTablet ? 12.sp : 10.sp,
                            color: AppColors.cardLightTextColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 4.sp),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: isTablet ? 16.sp : 20.sp,
                        color: AppColors.stepperTextColor,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 8.sp),
              Text(
                timeAgoText,
                style: AppTextStyles.cardText.copyWith(
                  fontSize: isTablet ? 12.sp : 10.sp,
                  color: AppColors.cardLightTextColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Seller card with real seller data ────────────────────────────────────────

class _SellerCard extends StatelessWidget {
  final FeedAdSeller seller;
  final String adId;
  final String adStatus;

  const _SellerCard({
    required this.seller,
    required this.adId,
    required this.adStatus,
  });

  String get _initials {
    final parts = seller.name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts[0].isNotEmpty) return parts[0][0].toUpperCase();
    return '?';
  }

  String get _subtitle {
    if (seller.createdAt.isNotEmpty) {
      try {
        final date = DateTime.parse(seller.createdAt).toLocal();
        final formattedDate = DateFormat('MMM yyyy').format(date);
        return 'Member since $formattedDate • ${seller.listingsCount} listings';
      } catch (e) {
        // Fallback
      }
    }
    return 'Member since Jan 2022 • 47 listings';
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    return GestureDetector(
      onTap: () {
        AuthGate.check(context, () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider(
                create: (context) =>
                    di.sl<PublicProfileBloc>()
                      ..add(FetchPublicProfileEvent(seller.sellerId)),
                child: const PublicProfileScreen(),
              ),
            ),
          );
        });
      },
      child: Container(
        padding: EdgeInsets.all(isTablet ? 14.sp : 12.sp),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: isTablet ? 48.sp : 44.sp,
                  height: isTablet ? 48.sp : 44.sp,
                  decoration: BoxDecoration(
                    color: AppColors.stepperTextColor,
                    borderRadius: BorderRadius.circular(isTablet ? 12.r : 11.r),
                    border: Border.all(
                      color: AppColors.whiteColor.withValues(alpha: 0.13),
                      width: 2.sp,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _initials,
                    style: AppTextStyles.title2.copyWith(
                      color: AppColors.whiteColor.withValues(alpha: 0.92),
                      fontSize: isTablet ? 16.sp : 16.sp,
                    ),
                  ),
                ),
                if (adStatus == 'active')
                  Positioned(
                    right: -2.sp,
                    bottom: -2.sp,
                    child: Container(
                      width: isTablet ? 12.sp : 14.sp,
                      height: isTablet ? 12.sp : 14.sp,
                      decoration: BoxDecoration(
                        color: AppColors.activeStatusColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.whiteColor,
                          width: 1.5.sp,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(width: isTablet ? 12.sp : 10.sp),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    seller.name,
                    style: AppTextStyles.title3.copyWith(
                      fontSize: isTablet ? 15.sp : null,
                    ),
                  ),
                  SizedBox(height: 2.sp),
                  Text(
                    _subtitle,
                    style: AppTextStyles.bodyMedium20.copyWith(
                      color: AppColors.TabColor,
                      fontSize: isTablet ? 12.sp : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabletHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HomeTopBar(
            onAvatarTap: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const MainNavigationScreen(initialIndex: 4),
                ),
                (route) => false,
              );
            },
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.sp),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 16.sp),
                CustomSearchTextField(
                  imagePath: AppImages.searchIcon,
                  searchController: TextEditingController(),
                  readOnly: true,
                  onTap: () {},
                ),
                SizedBox(height: 16.sp),
                TabletNavigationBar(
                  onHomeTap: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (_) =>
                            const MainNavigationScreen(initialIndex: 0),
                      ),
                      (route) => false,
                    );
                  },
                  onChatTap: () {
                    AuthGate.check(context, () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) =>
                              const MainNavigationScreen(initialIndex: 1),
                        ),
                        (route) => false,
                      );
                    });
                  },
                  onMyAdsTap: () {
                    AuthGate.check(context, () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) =>
                              const MainNavigationScreen(initialIndex: 3),
                        ),
                        (route) => false,
                      );
                    });
                  },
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
                SizedBox(height: 16.sp),
              ],
            ),
          ),
          const Divider(color: Color(0xFFF1F1F3), height: 1, thickness: 1),
        ],
      ),
    );
  }
}
