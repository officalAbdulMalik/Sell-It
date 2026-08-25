import 'dart:developer';
import 'package:share_plus/share_plus.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/core/widgets/bottom_sheets/map_action_bottom_sheet.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_description.dart';
import 'package:cell_it/features/home/presentation/widgets/home_top_bar.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/home/presentation/widgets/tablet_navigation_bar.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_details_app_bar.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_details_bottom_bar.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_details_section.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_info_header.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_media_carousel.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_photos_section.dart';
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
import 'package:cell_it/features/navigation/presentation/pages/main_navigation_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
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
    print("speicif ads------------------------");
    final isTablet = Responsive.isTablet(context);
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
          } else if (state is CreateRoomFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        child: Scaffold(
          backgroundColor: isTablet
              ? const Color(0xFF222222)
              : AppColors.bgColor,
          appBar: isTablet
              ? null
              : AdDetailsAppBar(product: widget.product),
          body: BlocBuilder<AdDetailsBloc, AdDetailsState>(
            builder: (context, state) {
              if (state is AdDetailsLoading || state is AdDetailsInitial) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is AdDetailsFailure) {
                return Center(child: Text(state.message));
              } else if (state is AdDetailsLoaded) {
                final data = state.data;
                if (isTablet) {
                  return _buildTabletLayout(context, data);
                } else {
                  return _buildMobileLayout(context, data);
                }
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
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdMediaCarousel(
            imageUrl: data.extractedImages.isNotEmpty
                ? data.extractedImages[0]
                : widget.product.imageUrl,
          ),
          SizedBox(height: 16.h),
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
          SizedBox(height: 16.h),
          AdTabs(
            selectedIndex: _selectedTabIndex,
            onTabChanged: (index) {
              setState(() {
                _selectedTabIndex = index;
              });
            },
          ),
          SizedBox(height: 10.h),
          _buildTabContent(context, data),
          if (_selectedTabIndex == 0) ...[
            SizedBox(height: 10.h),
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
            SizedBox(height: 10.h),
            SafetyTipsCard(reportedUserId: widget.product.sellerId),
          ],
          SizedBox(height: 10.h),
          AdRecommendedSection(adId: widget.product.id),
          SizedBox(height: 100.h),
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
                          _buildShareAndFavTablet(context),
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
                                AdMediaCarousel(
                                  imageUrl: data.extractedImages.isNotEmpty
                                      ? data.extractedImages[0]
                                      : widget.product.imageUrl,
                                ),
                                SizedBox(height: 16.h),
                                AdTabs(
                                  selectedIndex: _selectedTabIndex,
                                  onTabChanged: (index) {
                                    setState(() {
                                      _selectedTabIndex = index;
                                    });
                                  },
                                ),
                                SizedBox(height: 16.h),
                                _buildTabContent(context, data),
                                if (_selectedTabIndex == 0) ...[
                                  SizedBox(height: 16.h),
                                  SafetyTipsCard(
                                    reportedUserId: widget.product.sellerId,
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
                                SizedBox(height: 16.h),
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
                                SizedBox(height: 16.h),
                                Column(
                                  children: [
                                    SizedBox(
                                      width: double.infinity,
                                      height: 52.h,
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
                                    SizedBox(height: 12.h),
                                    SizedBox(
                                      width: double.infinity,
                                      height: 52.h,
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
                      SizedBox(height: 32.h),
                      AdRecommendedSection(adId: widget.product.id),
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

  Widget _buildShareAndFavTablet(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () {
            Share.share(
              'Check out this amazing product: ${widget.product.title} for ${widget.product.price} on Cell It!\n\nTap the link below to view it in the app:\nhttps://cell-it-7ba63.web.app/ad/${widget.product.id}',
            );
          }, // Add real share logic if needed
          child: Container(
            width: 40.w,
            height: 40.w,
            decoration: const BoxDecoration(
              color: AppColors.blackTextColor,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Image.asset(AppImages.share, height: 16.h, width: 16.w, color: Colors.white),
          ),
        ),
        SizedBox(width: 12.w),
        // Dummy favorite for now as SpecificAdsScreen might not use FavoriteBloc natively in the same way
        Container(
          width: 40.w,
          height: 40.w,
          decoration: const BoxDecoration(
            color: Color(0xFFE0E7FF),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.favorite_border_rounded,
            color: const Color(0xFF6366F1),
            size: 20.sp,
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

  Future<void> _onCallTapped(BuildContext context) async {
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
