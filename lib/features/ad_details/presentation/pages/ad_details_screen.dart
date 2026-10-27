import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cell_it/core/services/marketplace_analytics_service.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/core/widgets/bottom_sheets/auth_login_bottom_sheet.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_state.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_details_barrel.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/app_video_player.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class SpecificAdsScreen extends StatefulWidget {
  final HomeProductData product;

  const SpecificAdsScreen({super.key, required this.product});

  @override
  State<SpecificAdsScreen> createState() => _SpecificAdsScreenState();
}

class _SpecificAdsScreenState extends State<SpecificAdsScreen> {
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    final id = widget.product.id.isNotEmpty ? widget.product.id : '';
    context.read<RecommendedAdsBloc>().add(FetchRecommendedAds(id));
    MarketplaceAnalyticsService().trackInteraction(widget.product.id, 'view');
  }

  void _onChatTapped(BuildContext context) {
    AppVideoPlayer.pauseAll();
    MarketplaceAnalyticsService().trackInteraction(widget.product.id, 'chat');
    AuthGate.check(context, () {
      final profileState = context.read<ProfileBloc>().state;
      String? currentUserId;
      if (profileState is ProfileLoaded) {
        currentUserId = profileState.profileData.id;
      }
      final sellerId = widget.product.sellerId;
      if (currentUserId != null &&
          sellerId.isNotEmpty &&
          currentUserId == sellerId) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.cannotChatOwnListing)),
        );
        return;
      }

      final id = widget.product.id.isNotEmpty
          ? widget.product.id
          : '6a2109c098ab72505f75ba47';
      log("ad id is this ----------------------->>>$id");
      context.read<CreateRoomBloc>().add(CreateRoomRequested(adId: id));
    });
  }

  String _getSellerPhoneNumber(BuildContext context) {
    final adDetailsState = context.read<AdDetailsBloc>().state;
    String? phoneNumber;
    if (adDetailsState is AdDetailsLoaded) {
      phoneNumber = adDetailsState.data.seller?.phone;
      if (phoneNumber == null || phoneNumber.trim().isEmpty) {
        for (final f in adDetailsState.data.additionalFields) {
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

  Future<void> _onCallTapped(BuildContext context) async {
    AuthGate.check(context, () async {
      final phoneNumber = _getSellerPhoneNumber(context);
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

  @override
  Widget build(BuildContext context) {
    final bool isTablet = Responsive.isTablet(context);
    final id = widget.product.id.isNotEmpty ? widget.product.id : '';

    return BlocProvider(
      create: (context) =>
          AdDetailsBloc()..add(GetAdDetailsRequested(assessmentId: id)),
      child: BlocListener<CreateRoomBloc, CreateRoomState>(
        listener: (context, state) {
          if (state is CreateRoomSuccess) {
            final adDetailsState = context.read<AdDetailsBloc>().state;
            String sellerName = context.l10n.seller;
            String? otherUserId = widget.product.sellerId.isNotEmpty
                ? widget.product.sellerId
                : null;

            if (adDetailsState is AdDetailsLoaded) {
              sellerName =
                  adDetailsState.data.seller?.name ?? context.l10n.seller;
              otherUserId = adDetailsState.data.seller?.id ?? otherUserId;
            }

            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!context.mounted) return;
              AppVideoPlayer.pauseAll();
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(
                  builder: (_) => ConversationScreen(
                    adId: widget.product.id.isNotEmpty
                        ? widget.product.id
                        : '6a2109c098ab72505f75ba47',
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
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            });
          }
        },
        child: BlocBuilder<CreateRoomBloc, CreateRoomState>(
          builder: (context, chatState) {
            final isChatLoading = chatState is CreateRoomLoading;

            return BlocBuilder<AdDetailsBloc, AdDetailsState>(
              builder: (context, state) {
                if (state is AdDetailsLoading || state is AdDetailsInitial) {
                  return const Scaffold(
                    backgroundColor: AppColors.bgColor,
                    body: Center(child: CircularProgressIndicator()),
                  );
                } else if (state is AdDetailsFailure) {
                  return Scaffold(
                    backgroundColor: AppColors.bgColor,
                    body: Center(child: Text(state.message)),
                  );
                } else if (state is AdDetailsLoaded) {
                  final data = state.data;

                  if (isTablet) {
                    return Scaffold(
                      backgroundColor: AppColors.bgColor,
                      body: TabletAdDetailsView(
                        product: widget.product,
                        data: data,
                        selectedTabIndex: _selectedTabIndex,
                        onTabChanged: (index) {
                          setState(() => _selectedTabIndex = index);
                        },
                        onChatTapped: () => _onChatTapped(context),
                        onCallTapped: () => _onCallTapped(context),
                        isChatLoading: isChatLoading,
                      ),
                    );
                  }

                  return MobileAdDetailsView(
                    product: widget.product,
                    data: data,
                    selectedTabIndex: _selectedTabIndex,
                    onTabChanged: (index) {
                      setState(() => _selectedTabIndex = index);
                    },
                    onChatTapped: () => _onChatTapped(context),
                    onCallTapped: () => _onCallTapped(context),
                    isChatLoading: isChatLoading,
                  );
                }
                return const SizedBox();
              },
            );
          },
        ),
      ),
    );
  }
}
