import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/core/widgets/bottom_sheets/map_action_bottom_sheet.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_description.dart';
import 'package:cell_it/features/home/presentation/widgets/home_top_bar.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/home/presentation/widgets/tablet_navigation_bar.dart';
import 'package:cell_it/features/navigation/presentation/pages/main_navigation_screen.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_details_app_bar.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_details_bottom_bar.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_details_section.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_info_header.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_media_carousel.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_recommended_section.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_tabs.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/safety_tips_card.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/seller_profile_card.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/features/ad_details/presentation/bloc/ad_details_bloc.dart';
import 'package:cell_it/features/ad_details/presentation/bloc/ad_details_event.dart';
import 'package:cell_it/features/ad_details/presentation/bloc/ad_details_state.dart';
import 'package:cell_it/features/ad_details/presentation/bloc/recommended_ads_bloc/recommended_ads_bloc.dart';
import 'package:cell_it/features/ad_details/presentation/bloc/recommended_ads_bloc/recommended_ads_event.dart';
import 'package:cell_it/features/chat/presentation/bloc/create_room_bloc/create_room_bloc.dart';
import 'package:cell_it/features/chat/presentation/bloc/create_room_bloc/create_room_event.dart';
import 'package:cell_it/features/chat/presentation/bloc/create_room_bloc/create_room_state.dart';
import 'package:cell_it/features/chat/presentation/pages/conversation_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/utils/share_helper.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/di/injection_container.dart' as di;
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_event.dart';
import 'package:cell_it/features/profile/presentation/screens/public_profile_screen.dart';
import 'package:cell_it/core/services/marketplace_analytics_service.dart';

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
    MarketplaceAnalyticsService().trackInteraction(widget.product.id, 'view');
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = Responsive.isTablet(context);
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            final id = widget.product.id.isNotEmpty
                ? widget.product.id
                : '';
            return AdDetailsBloc()
              ..add(GetAdDetailsRequested(assessmentId: id));
          },
        ),
        BlocProvider(
          create: (context) {
            final id = widget.product.id.isNotEmpty
                ? widget.product.id
                : '';
            return RecommendedAdsBloc()..add(FetchRecommendedAds(id));
          },
        ),
        BlocProvider(create: (_) => CreateRoomBloc()),
      ],
      child: BlocListener<CreateRoomBloc, CreateRoomState>(
        listener: (context, state) {
          if (state is CreateRoomSuccess) {
            final adDetailsState = context.read<AdDetailsBloc>().state;
            String sellerName = "Seller";
            String? otherUserId = widget.product.sellerId.isNotEmpty ? widget.product.sellerId : null;
            
            if (adDetailsState is AdDetailsLoaded) {
              sellerName = adDetailsState.data.seller?.name ?? "Seller";
              otherUserId = adDetailsState.data.seller?.id ?? otherUserId;
            }

            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!context.mounted) return;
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
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            });
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.bgColor,
          appBar: isTablet ? null : AdDetailsAppBar(product: widget.product),
          body: BlocBuilder<AdDetailsBloc, AdDetailsState>(
            builder: (context, state) {
              if (state is AdDetailsLoading || state is AdDetailsInitial) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is AdDetailsFailure) {
                return Center(child: Text(state.message));
              } else if (state is AdDetailsLoaded) {
                final data = state.data;
                return isTablet
                    ? _buildTabletLayout(context, data)
                    : _buildMobileLayout(context, data);
              }
              return const SizedBox();
            },
          ),
          bottomNavigationBar: isTablet
              ? null
              : BlocBuilder<CreateRoomBloc, CreateRoomState>(
                  builder: (context, state) {
                    return AdDetailsBottomBar(
                      isChatLoading: state is CreateRoomLoading,
                      onChatTapped: () => _onChatTapped(context),
                      onCallTapped: () => _onCallTapped(context),
                    );
                  },
                ),
        ),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, data) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 16.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdMediaCarousel(
            imageUrl: data.extractedImages.isNotEmpty
                ? data.extractedImages[0]
                : widget.product.imageUrl,
          ),
          SizedBox(height: 16.sp),
          AdInfoHeader(
            ontap: () {
              AppBottomSheet.show(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) =>
                    MapActionBottomSheet(location: widget.product.location),
              );
            },
            product: widget.product,
            data: data,
          ),
          SizedBox(height: 16.sp),
          AdTabs(
            selectedIndex: _selectedTabIndex,
            onTabChanged: (index) {
              setState(() {
                _selectedTabIndex = index;
              });
            },
          ),
          SizedBox(height: 10.sp),
          _buildTabContent(context, data),
          if (_selectedTabIndex == 0) ...[
            SizedBox(height: 10.sp),
            SellerProfileCard(
              userName: data?.seller?.name ?? "Seller",
              memberSince: data?.seller?.memberSince ?? '',
              listingCount: data?.seller?.totalListings ?? 0,
              isLive: data?.status == 'active',
              onTap: () {
                AuthGate.check(context, () {
                  final sellerId = widget.product.sellerId;
                  if (sellerId.isNotEmpty) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BlocProvider(
                          create: (context) => di.sl<PublicProfileBloc>()
                            ..add(FetchPublicProfileEvent(sellerId)),
                          child: const PublicProfileScreen(),
                        ),
                      ),
                    );
                  }
                });
              },
            ),
            SizedBox(height: 10.sp),
            SafetyTipsCard(reportedUserId: widget.product.sellerId),
          ],
          SizedBox(height: 10.sp),
          AdRecommendedSection(adId: widget.product.id),
          SizedBox(height: 100.sp),
        ],
      ),
    );
  }

  Widget _buildTabletLayout(BuildContext context, data) {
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
                    horizontal: 32.sp,
                    vertical: 32.sp,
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
                          _buildShareAndFavTablet(context),
                        ],
                      ),
                      SizedBox(height: 24.sp),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 15,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AdMediaCarousel(
                                  imageUrl: data.extractedImages.isNotEmpty
                                      ? data.extractedImages[0]
                                      : widget.product.imageUrl,
                                ),
                                SizedBox(height: 16.sp),
                                AdTabs(
                                  selectedIndex: _selectedTabIndex,
                                  onTabChanged: (index) {
                                    setState(() {
                                      _selectedTabIndex = index;
                                    });
                                  },
                                ),
                                SizedBox(height: 16.sp),
                                _buildTabContent(context, data),
                                if (_selectedTabIndex == 0) ...[
                                  SizedBox(height: 16.sp),
                                  SafetyTipsCard(
                                    reportedUserId: widget.product.sellerId,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          SizedBox(width: 24.sp),
                          Expanded(
                            flex: 10,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AdInfoHeader(
                                  ontap: () {
                                    AppBottomSheet.show(
                                      context: context,
                                      isScrollControlled: true,
                                      backgroundColor: Colors.transparent,
                                      builder: (context) =>
                                          MapActionBottomSheet(
                                            location: widget.product.location,
                                          ),
                                    );
                                  },
                                  product: widget.product,
                                  data: data,
                                ),
                                SizedBox(height: 16.sp),
                                SellerProfileCard(
                                  userName: data?.seller?.name ?? "Seller",
                                  memberSince: data?.seller?.memberSince ?? '',
                                  listingCount: data?.seller?.totalListings ?? 0,
                                  isLive: data?.status == 'active',
                                  onTap: () {
                                    AuthGate.check(context, () {
                                      final sellerId = widget.product.sellerId;
                                      if (sellerId.isNotEmpty) {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => BlocProvider(
                                              create: (context) => di.sl<PublicProfileBloc>()
                                                ..add(FetchPublicProfileEvent(sellerId)),
                                              child: const PublicProfileScreen(),
                                            ),
                                          ),
                                        );
                                      }
                                    });
                                  },
                                ),
                                SizedBox(height: 16.sp),
                                Column(
                                  children: [
                                    SizedBox(
                                      width: double.infinity,
                                      height: 52.sp,
                                      child: ElevatedButton.icon(
                                        onPressed: () => _onCallTapped(context),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              AppColors.blackTextColor,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12.r,
                                            ),
                                          ),
                                        ),
                                        icon: Icon(
                                          Icons.phone_outlined,
                                          color: Colors.white,
                                          size: 20.sp,
                                        ),
                                        label: Text(
                                          'Show phone number',
                                          style: AppTextStyles.buttonText4
                                              .copyWith(color: Colors.white),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 12.sp),
                                    SizedBox(
                                      width: double.infinity,
                                      height: 52.sp,
                                      child:
                                          BlocBuilder<
                                            CreateRoomBloc,
                                            CreateRoomState
                                          >(
                                            builder: (context, chatState) {
                                              final isChatLoading =
                                                  chatState
                                                      is CreateRoomLoading;
                                              return ElevatedButton.icon(
                                                onPressed: isChatLoading
                                                    ? null
                                                    : () => _onChatTapped(
                                                        context,
                                                      ),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: AppColors
                                                      .primaryColor,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          12.r,
                                                        ),
                                                  ),
                                                ),
                                                icon: isChatLoading
                                                    ? SizedBox(
                                                        width: 20.sp,
                                                        height: 20.sp,
                                                        child:
                                                            const CircularProgressIndicator(
                                                              color:
                                                                  Colors.white,
                                                              strokeWidth: 2,
                                                            ),
                                                      )
                                                    : Icon(
                                                        Icons
                                                            .chat_bubble_outline,
                                                        color: Colors.white,
                                                        size: 20.sp,
                                                      ),
                                                label: Text(
                                                  'Chat',
                                                  style: AppTextStyles
                                                      .buttonText4
                                                      .copyWith(
                                                        color: Colors.white,
                                                      ),
                                                ),
                                              );
                                            },
                                          ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 32.sp),
                      AdRecommendedSection(adId: widget.product.id),
                      SizedBox(height: 100.sp),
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

  Widget _buildShareAndFavTablet(BuildContext context) {
    final deepLink = 'cellit://ad/${widget.product.id}';
    final shareText =
        '📱 Check out this listing on Cell It!\n\n'
        '🔥 Item: ${widget.product.title}\n'
        '💰 Price: ${widget.product.price}\n\n'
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
              'mailto:?subject=${Uri.encodeComponent('Check out this listing on Cell It: ${widget.product.title}')}&body=${Uri.encodeComponent(shareText)}',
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
                imageUrl: widget.product.imageUrl,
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
        Container(
          width: 32.sp,
          height: 32.sp,
          decoration: const BoxDecoration(
            color: Color(0xFFE0E7FF),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.favorite_border_rounded,
            color: const Color(0xFF6366F1),
            size: 16.sp,
          ),
        ),
      ],
    );
  }

  Widget _buildTabContent(BuildContext context, data) {
    switch (_selectedTabIndex) {
      case 0:
        return AdDescription(data: data);
      case 1:
        return AdDetailsSection(data: data);
      default:
        return AdDescription(data: data);
    }
  }

  void _onChatTapped(BuildContext context) {
    MarketplaceAnalyticsService().trackInteraction(widget.product.id, 'chat');
    AuthGate.check(context, () {
      final id = widget.product.id.isNotEmpty
          ? widget.product.id
          : '6a2109c098ab72505f75ba47';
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
          await launchUrl(
            phoneUri,
            mode: LaunchMode.externalApplication,
          );
        } else {
          await launchUrl(phoneUri);
        }
      } catch (_) {}
    });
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
            padding: EdgeInsets.symmetric(horizontal: 32.sp),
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
                        builder: (_) => const MainNavigationScreen(initialIndex: 0),
                      ),
                      (route) => false,
                    );
                  },
                  onChatTap: () {
                    AuthGate.check(context, () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) => const MainNavigationScreen(initialIndex: 1),
                        ),
                        (route) => false,
                      );
                    });
                  },
                  onMyAdsTap: () {
                    AuthGate.check(context, () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) => const MainNavigationScreen(initialIndex: 3),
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
