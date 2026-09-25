import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/utils/share_helper.dart';
import 'package:cell_it/core/widgets/bottom_sheets/auth_login_bottom_sheet.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_state.dart';
import 'package:cell_it/features/ad_details/data/models/ad_details_model.dart';
import 'package:cell_it/features/ad_details/presentation/bloc/recommended_ads_bloc/recommended_ads_bloc.dart';
import 'package:cell_it/features/ad_details/presentation/bloc/recommended_ads_bloc/recommended_ads_event.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_description.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_details_section.dart';
import 'package:cell_it/features/chat/presentation/bloc/create_room_bloc/create_room_bloc.dart';
import 'package:cell_it/features/chat/presentation/bloc/create_room_bloc/create_room_event.dart';
import 'package:cell_it/features/chat/presentation/bloc/create_room_bloc/create_room_state.dart';
import 'package:cell_it/features/chat/presentation/pages/conversation_screen.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_bloc.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_event.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_state.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/app_video_player.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_ad_detail/feed_ad_detail_barrel.dart';

class FeedAdDetailScreen extends StatelessWidget {
  final String id;
  final FeedItemModel? previewItem;
  final String? previewImageUrl;
  final String? previewVideoUrl;

  const FeedAdDetailScreen({
    super.key,
    required this.id,
    this.previewItem,
    this.previewImageUrl,
    this.previewVideoUrl,
  });

  @override
  Widget build(BuildContext context) {
    return FeedAdDetailView(
      id: id,
      previewItem: previewItem,
      previewImageUrl: previewImageUrl,
      previewVideoUrl: previewVideoUrl,
    );
  }
}

class FeedAdDetailView extends StatefulWidget {
  final String id;
  final FeedItemModel? previewItem;
  final String? previewImageUrl;
  final String? previewVideoUrl;

  const FeedAdDetailView({
    super.key,
    required this.id,
    this.previewItem,
    this.previewImageUrl,
    this.previewVideoUrl,
  });

  @override
  State<FeedAdDetailView> createState() => _FeedAdDetailViewState();
}

class _FeedAdDetailViewState extends State<FeedAdDetailView> {
  int _selectedTabIndex = 0;

  String? get _effectiveVideoUrl =>
      widget.previewVideoUrl ?? widget.previewItem?.videoUrl;

  String? get _effectiveImageUrl =>
      widget.previewImageUrl ?? widget.previewItem?.firstImage;

  @override
  void initState() {
    super.initState();
    context.read<FeedAdBloc>().add(FeedAdFetchRequested(widget.id));
    context.read<RecommendedAdsBloc>().add(FetchRecommendedAds(widget.id));
  }

  @override
  Widget build(BuildContext context) {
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
            AppVideoPlayer.pauseAll();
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
            if (state.isUnauthorized) {
              AuthLoginBottomSheet.show(context);
            }
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          });
        }
      },
      child: isTablet
          ? TabletFeedAdDetailView(
              id: widget.id,
              previewItem: widget.previewItem,
              selectedTabIndex: _selectedTabIndex,
              onTabChanged: (i) => setState(() => _selectedTabIndex = i),
              onCallTapped: _onCallTapped,
              onChatTapped: () => _onChatTapped(context),
              onRetry: () => context.read<FeedAdBloc>().add(
                    FeedAdFetchRequested(widget.id),
                  ),
              buildTabContent: _buildTabContent,
              toAdDetailsModel: _toAdDetailsModel,
            )
          : MobileFeedAdDetailView(
              id: widget.id,
              previewItem: widget.previewItem,
              effectiveVideoUrl: _effectiveVideoUrl,
              effectiveImageUrl: _effectiveImageUrl,
              selectedTabIndex: _selectedTabIndex,
              onTabChanged: (i) => setState(() => _selectedTabIndex = i),
              onShare: _handleShare,
              onCallTapped: _onCallTapped,
              onChatTapped: () => _onChatTapped(context),
              onRetry: () => context.read<FeedAdBloc>().add(
                    FeedAdFetchRequested(widget.id),
                  ),
              buildTabContent: _buildTabContent,
              toAdDetailsModel: _toAdDetailsModel,
            ),
    );
  }

  void _handleShare() {
    final state = context.read<FeedAdBloc>().state;
    FeedItemModel? ad = widget.previewItem;
    if (state is FeedAdLoaded) {
      ad = state.ad;
    }
    if (ad == null) return;

    final condition = ad.aiAnalysis.detectedCondition.isNotEmpty
        ? ad.aiAnalysis.detectedCondition
        : 'Used';

    final deepLink = 'https://cell-it-7ba63.web.app/ad/${ad.id}';
    final text =
        '📱 Check out this listing on Sell It!\n\n'
        '🔥 Item: ${ad.displayTitle}\n'
        '💰 Price: ${ad.displayPrice}\n'
        '✨ Condition: $condition\n\n'
        'Tap the link below to view it in the app:\n'
        '$deepLink\n\n'
        'Or download the Sell It app from the App Store or Google Play to view more details and contact the seller!';

    final box = context.findRenderObject() as RenderBox?;
    Rect? origin;
    if (box != null && box.hasSize && box.size.width > 0 && box.size.height > 0) {
      origin = box.localToGlobal(Offset.zero) & box.size;
    }

    ShareHelper.shareAd(
      context: context,
      imageUrl: ad.firstImage,
      text: text,
      sharePositionOrigin: origin,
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

  void _onChatTapped(BuildContext context) {
    AppVideoPlayer.pauseAll();
    AuthGate.check(context, () {
      final feedState = context.read<FeedAdBloc>().state;
      final profileState = context.read<ProfileBloc>().state;

      String? currentUserId;
      if (profileState is ProfileLoaded) {
        currentUserId = profileState.profileData.id;
      }

      String? sellerId;
      if (feedState is FeedAdLoaded) {
        sellerId = feedState.seller.sellerId.isNotEmpty
            ? feedState.seller.sellerId
            : feedState.ad.user.id;
      }

      if (currentUserId != null &&
          sellerId != null &&
          currentUserId.isNotEmpty &&
          sellerId.isNotEmpty &&
          currentUserId == sellerId) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('You cannot start a chat on your own listing.'),
          ),
        );
        return;
      }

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
