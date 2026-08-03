import 'dart:developer';

import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/core/widgets/bottom_sheets/map_action_bottom_sheet.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_description.dart';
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

class SpecificAdsScreen extends StatefulWidget {
  final HomeProductData product;

  const SpecificAdsScreen({super.key, required this.product});

  @override
  State<SpecificAdsScreen> createState() => _SpecificAdsScreenState();
}

class _SpecificAdsScreenState extends State<SpecificAdsScreen> {
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    print("speicif ads------------------------");
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            final id = widget.product.id.isNotEmpty
                ? widget.product.id
                : ''; // fallback to user's specified ID if empty for testing
            return AdDetailsBloc()
              ..add(GetAdDetailsRequested(assessmentId: id));
          },
        ),
        BlocProvider(
          create: (context) {
            final id = widget.product.id.isNotEmpty ? widget.product.id : '';
            print("id is---------------------->$id");
            return RecommendedAdsBloc()..add(FetchRecommendedAds(id));
          },
        ),
        BlocProvider(create: (_) => CreateRoomBloc()),
      ],
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: AdDetailsAppBar(product: widget.product),
        body: BlocBuilder<AdDetailsBloc, AdDetailsState>(
          builder: (context, state) {
            if (state is AdDetailsLoading || state is AdDetailsInitial) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is AdDetailsFailure) {
              return Center(child: Text(state.message));
            } else if (state is AdDetailsLoaded) {
              final data = state.data;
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
                          builder: (context) => MapActionBottomSheet(location: widget.product.location),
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
                      const SellerProfileCard(userName: "James Mitchell"),
                      SizedBox(height: 10.h),
                      SafetyTipsCard(reportedUserId: widget.product.sellerId),
                    ],
                    SizedBox(height: 10.h),

                    AdRecommendedSection(adId: widget.product.id),
                    SizedBox(height: 30.h),
                    // Adding a bottom spacer so content isn't hidden behind the fixed bottom bar
                    SizedBox(height: 100.h),
                  ],
                ),
              );
            }
            return const SizedBox();
          },
        ),
        bottomNavigationBar: BlocConsumer<CreateRoomBloc, CreateRoomState>(
          listener: (context, state) {
            if (state is CreateRoomSuccess) {
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(
                  builder: (_) => ConversationScreen(
                    adId: widget.product.id.isNotEmpty
                        ? widget.product.id
                        : '6a2109c098ab72505f75ba47',
                    sellerName:
                        "James Mitchell", // Currently matching the static seller profile card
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
              onCallTapped: () => _onCallTapped(context),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTabContent(BuildContext context, data) {
    switch (_selectedTabIndex) {
      case 0:
        return AdDescription(data: data);
      case 1:
        return AdDetailsSection(data: data);
      case 2:
        return AdPhotosSection(
          data: data,
          onChatTapped: () => _onChatTapped(context),
          onCallTapped: () => _onCallTapped(context),
        );
      default:
        return AdDescription(data: data);
    }
  }

  void _onChatTapped(BuildContext context) {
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
