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
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_description.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_details_bottom_bar.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_details_section.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_media_carousel.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_photos_section.dart';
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
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/features/home/presentation/widgets/home_top_bar.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/home/presentation/widgets/tablet_navigation_bar.dart';

class FeedAdDetailScreen extends StatefulWidget {
  final String id;
  final FeedItemModel? previewItem;

  const FeedAdDetailScreen({super.key, required this.id, this.previewItem});

  @override
  State<FeedAdDetailScreen> createState() => _FeedAdDetailScreenState();
}

class _FeedAdDetailScreenState extends State<FeedAdDetailScreen> {
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<FeedAdBloc>().add(FeedAdFetchRequested(widget.id));
    context.read<RecommendedAdsBloc>().add(FetchRecommendedAds(widget.id));
  }

  @override
  Widget build(BuildContext context) {
    log('feed specific screen');
    final isTablet = Responsive.isTablet(context);

    return Scaffold(
      backgroundColor: isTablet ? const Color(0xFF222222) : AppColors.bgColor,
      appBar: isTablet ? null : _buildAppBar(),
      bottomNavigationBar: isTablet
          ? null
          : BlocConsumer<CreateRoomBloc, CreateRoomState>(
              listener: (context, state) {
                if (state is CreateRoomSuccess) {
                  final feedState = context.read<FeedAdBloc>().state;
                  String sellerName = 'Seller';
                  String? otherUserId;
                  if (feedState is FeedAdLoaded) {
                    sellerName = feedState.ad.user.name;
                    otherUserId = feedState.ad.user.id;
                  }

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
                } else if (state is CreateRoomFailure) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(state.message)));
                }
              },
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
            return _buildContent(context, state);
          }
          return const SizedBox.shrink();
        },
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
        padding: EdgeInsets.only(left: 16.w),
        child: IconButton(
          icon: Image.asset(AppImages.arrowleft, width: 24.w, height: 24.w),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      actions: [
        Builder(
          builder: (innerContext) => GestureDetector(
            onTap: () =>
                AuthGate.check(innerContext, () => _shareAd(innerContext)),
            child: Container(
              height: 34.h,
              width: 34.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(17.r),
                color: AppColors.containerColor,
              ),
              child: Center(
                child: Image.asset(AppImages.share, height: 13.h, width: 13.w),
              ),
            ),
          ),
        ),
        SizedBox(width: 7.w),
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
                height: 34.h,
                width: 34.w,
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
        SizedBox(width: 12.w),
      ],
    );
  }

  Future<void> _shareAd(BuildContext innerContext) async {
    final state = innerContext.read<FeedAdBloc>().state;
    FeedItemModel? ad = widget.previewItem;
    if (state is FeedAdLoaded) {
      ad = state.ad;
    }

    if (ad == null) return;

    final title = ad.displayTitle;
    final price = ad.displayPrice;
    final condition = ad.aiAnalysis.detectedCondition.isNotEmpty
        ? ad.aiAnalysis.detectedCondition
        : 'Used';

    final deepLink = 'cellit://ad/${ad.id}';
    final text =
        '📱 Check out this listing on Cell It!\n\n'
        '🔥 Item: $title\n'
        '💰 Price: $price\n'
        '✨ Condition: $condition\n\n'
        'Tap the link below to view it in the app:\n'
        '$deepLink\n\n'
        'Or download the Cell It app from the App Store or Google Play to view more details and contact the seller!';

    final imageUrl = ad.firstImage;

    if (imageUrl.isEmpty) {
      Share.share(text);
      return;
    }

    try {
      showDialog(
        context: innerContext,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/share_ad_image.jpg');

      final request = await HttpClient().getUrl(Uri.parse(imageUrl));
      final response = await request.close();

      final bytes = <int>[];
      await for (var chunk in response) {
        bytes.addAll(chunk);
      }

      await file.writeAsBytes(bytes);

      if (mounted) Navigator.pop(innerContext); // dismiss loading dialog

      await Share.shareXFiles([XFile(file.path)], text: text);
    } catch (e) {
      if (mounted) Navigator.pop(innerContext); // dismiss loading dialog
      Share.share(text);
    }
  }

  // ── Loading / Preview ──────────────────────────────────────────────────────

  Widget _buildLoadingOrPreview() {
    final preview = widget.previewItem;
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (preview != null && preview.firstImage.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: SizedBox(
                height: 240.h,
                width: double.infinity,
                child: CachedNetworkImage(
                  imageUrl: preview.firstImage,
                  fit: BoxFit.cover,
                  fadeInDuration: Duration.zero,
                  fadeOutDuration: Duration.zero,
                  placeholderFadeInDuration: Duration.zero,
                  errorWidget: (context, url, error) => _imagePlaceholder(height: 240.h),
                ),
              ),
            )
          else
            _imagePlaceholder(height: 240.h),
          SizedBox(height: 20.h),
          Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 30.h,
                  width: 200.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                SizedBox(height: 12.h),
                Container(
                  height: 20.h,
                  width: 120.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                SizedBox(height: 24.h),
                Container(
                  height: 16.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  height: 16.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  height: 16.h,
                  width: 250.w,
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
    final isTablet = Responsive.isTablet(context);
    if (isTablet) {
      return _buildTabletLayout(context, state);
    }

    final ad = state.ad;
    final adModel = _toAdDetailsModel(ad);

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Media carousel or Video Player
          if (ad.videoUrl != null && ad.videoUrl!.isNotEmpty)
            AppVideoPlayer(videoUrl: ad.videoUrl, height: 240.h)
          else
            AdMediaCarousel(imageUrl: ad.firstImage),
          SizedBox(height: 16.h),

          // Price + title + seller info
          _InfoCard(ad: ad, seller: state.seller),
          SizedBox(height: 16.h),

          // Tabs
          AdTabs(
            selectedIndex: _selectedTabIndex,
            onTabChanged: (i) => setState(() => _selectedTabIndex = i),
          ),
          SizedBox(height: 10.h),

          // Tab content
          _buildTabContent(context, adModel),

          // Seller card & safety tips (only on Overview tab)
          if (_selectedTabIndex == 0) ...[
            SizedBox(height: 10.h),
            _SellerCard(seller: state.seller, adId: ad.id, adStatus: ad.status),
            SizedBox(height: 10.h),
            SafetyTipsCard(reportedUserId: state.seller.sellerId),
          ],
          SizedBox(height: 24.h),
          AdRecommendedSection(adId: ad.id),
          SizedBox(height: 100.h),
        ],
      ),
    );
  }

  Widget _buildTabletLayout(BuildContext context, FeedAdLoaded state) {
    final ad = state.ad;
    final adModel = _toAdDetailsModel(ad);

    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1000),
        decoration: const BoxDecoration(color: AppColors.bgColor),
        child: Column(
          children: [
            SafeArea(bottom: false, child: _TabletHeader()),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 32.w,
                    vertical: 32.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.arrow_back,
                              size: 24.sp,
                              color: AppColors.blackTextColor,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                          _buildShareAndFavTablet(context, ad),
                        ],
                      ),
                      SizedBox(height: 24.h),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 15,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (ad.videoUrl != null &&
                                    ad.videoUrl!.isNotEmpty)
                                  AppVideoPlayer(
                                    videoUrl: ad.videoUrl,
                                    height: 240.h,
                                  )
                                else
                                  AdMediaCarousel(imageUrl: ad.firstImage),
                                SizedBox(height: 16.h),
                                AdTabs(
                                  selectedIndex: _selectedTabIndex,
                                  onTabChanged: (i) =>
                                      setState(() => _selectedTabIndex = i),
                                ),
                                SizedBox(height: 16.h),
                                _buildTabContent(context, adModel),
                                if (_selectedTabIndex == 0) ...[
                                  SizedBox(height: 16.h),
                                  SafetyTipsCard(
                                    reportedUserId: state.seller.sellerId,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          SizedBox(width: 24.w),
                          Expanded(
                            flex: 10,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _InfoCard(ad: ad, seller: state.seller),
                                SizedBox(height: 16.h),
                                _SellerCard(
                                  seller: state.seller,
                                  adId: ad.id,
                                  adStatus: ad.status,
                                ),
                                SizedBox(height: 16.h),
                                _buildTabletActionButtons(context, ad),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 32.h),
                      AdRecommendedSection(adId: ad.id),
                      SizedBox(height: 100.h),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShareAndFavTablet(BuildContext context, ad) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => AuthGate.check(context, () => _shareAd(context)),
          child: Container(
            width: 40.w,
            height: 40.w,
            decoration: const BoxDecoration(
              color: AppColors.blackTextColor,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Image.asset(
              AppImages.share,
              height: 16.h,
              width: 16.w,
              color: Colors.white,
            ),
          ),
        ),
        SizedBox(width: 12.w),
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
                width: 40.w,
                height: 40.w,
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
                  size: 20.sp,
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
          height: 52.h,
          child: ElevatedButton.icon(
            onPressed: () => _onCallTapped(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.blackTextColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            icon: Icon(Icons.phone_outlined, color: Colors.white, size: 20.sp),
            label: Text(
              'Show phone number',
              style: AppTextStyles.buttonText4.copyWith(color: Colors.white),
            ),
          ),
        ),
        SizedBox(height: 12.h),
        SizedBox(
          width: double.infinity,
          height: 52.h,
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
                    ? SizedBox(
                        width: 20.sp,
                        height: 20.sp,
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(
                        Icons.chat_bubble_outline,
                        color: Colors.white,
                        size: 20.sp,
                      ),
                label: Text(
                  'Chat',
                  style: AppTextStyles.buttonText4.copyWith(
                    color: Colors.white,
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
      // case 2:
      //   return AdPhotosSection(
      //     data: adModel,
      //     onChatTapped: () => _onChatTapped(context),
      //     onCallTapped: _onCallTapped,
      //   );
      default:
        return AdDescription(data: adModel);
    }
  }

  // ── Error ──────────────────────────────────────────────────────────────────

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 52.sp,
              color: AppColors.redColor1,
            ),
            SizedBox(height: 12.h),
            Text('Failed to load ad', style: AppTextStyles.title2),
            SizedBox(height: 6.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.descriptions.copyWith(
                color: AppColors.cardLightTextColor,
              ),
            ),
            SizedBox(height: 20.h),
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

  Future<void> _onCallTapped() async {
    AuthGate.check(context, () async {
      final Uri phoneUri = Uri(scheme: 'tel', path: '+1234567890');
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not launch phone dialer')),
          );
        }
      }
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
    additionalFields: [
      ...ad.aiAnalysis.additionalFields,
      ...ad.additionalFields,
    ],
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
    DateTime createdAtDate = DateTime.tryParse(ad.createdAt) ?? DateTime.now();
    String timeAgoText = DateFormat('dd MMM, yyyy').format(createdAtDate);

    return Container(
      padding: EdgeInsets.symmetric(vertical: 13.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(10.r),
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
                    fontSize: 29.sp,
                    color: AppColors.blackTextColor,
                  ),
                ),
              ),
              if (ad.aiAnalysis.detectedCondition.isNotEmpty)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 6.5.w,
                    vertical: 4.5.h,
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
                    style: AppTextStyles.cardText1.copyWith(fontSize: 8.sp),
                  ),
                ),
            ],
          ),
          SizedBox(height: 5.h),
          Text(
            ad.displayTitle,
            style: AppTextStyles.title2.copyWith(fontSize: 12.sp),
          ),
          SizedBox(height: 5.h),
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
                        height: 15.h,
                        width: 15.w,
                      ),
                      SizedBox(width: 3.w),
                      Flexible(
                        child: Text(
                          ad.location,
                          style: AppTextStyles.cardText.copyWith(
                            fontSize: 10.sp,
                            color: AppColors.cardLightTextColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20.sp,
                        color: AppColors.stepperTextColor,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                timeAgoText,
                style: AppTextStyles.cardText.copyWith(
                  fontSize: 10.sp,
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
        padding: EdgeInsets.all(12.sp),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 44.w,
                  height: 44.h,
                  decoration: BoxDecoration(
                    color: AppColors.stepperTextColor,
                    borderRadius: BorderRadius.circular(11.r),
                    border: Border.all(
                      color: AppColors.whiteColor.withValues(alpha: 0.13),
                      width: 2.w,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _initials,
                    style: AppTextStyles.title2.copyWith(
                      color: AppColors.whiteColor.withValues(alpha: 0.92),
                      fontSize: 16.sp,
                    ),
                  ),
                ),
                if (adStatus == 'active')
                  Positioned(
                    right: -2.w,
                    bottom: -2.h,
                    child: Container(
                      width: 14.w,
                      height: 14.w,
                      decoration: BoxDecoration(
                        color: AppColors.activeStatusColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.whiteColor,
                          width: 2.w,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(seller.name, style: AppTextStyles.title3),
                  SizedBox(height: 2.h),
                  Text(
                    _subtitle,
                    style: AppTextStyles.bodyMedium20.copyWith(
                      color: AppColors.TabColor,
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
          const HomeTopBar(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 16.h),
                CustomSearchTextField(
                  imagePath: AppImages.searchIcon,
                  searchController: TextEditingController(),
                  readOnly: true,
                  onTap: () {},
                ),
                SizedBox(height: 16.h),
                TabletNavigationBar(
                  onHomeTap: () => Navigator.pop(context),
                  onChatTap: () {},
                  onMyAdsTap: () {},
                  onSellTap: () {},
                ),
                SizedBox(height: 16.h),
              ],
            ),
          ),
          const Divider(color: Color(0xFFF1F1F3), height: 1, thickness: 1),
        ],
      ),
    );
  }
}
