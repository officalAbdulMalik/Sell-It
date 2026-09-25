import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/di/injection_container.dart' as di;
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/core/widgets/bottom_sheets/map_action_bottom_sheet.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_description.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_details_section.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_info_header.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_media_carousel.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_recommended_section.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_tabs.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/safety_tips_card.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/seller_profile_card.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/tablet/tablet_ad_details_header.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/tablet/tablet_share_bar.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_event.dart';
import 'package:cell_it/features/profile/presentation/screens/public_profile_screen.dart';

class TabletAdDetailsView extends StatelessWidget {
  final HomeProductData product;
  final dynamic data;
  final int selectedTabIndex;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onChatTapped;
  final VoidCallback onCallTapped;
  final bool isChatLoading;

  const TabletAdDetailsView({
    super.key,
    required this.product,
    required this.data,
    required this.selectedTabIndex,
    required this.onTabChanged,
    required this.onChatTapped,
    required this.onCallTapped,
    this.isChatLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1000),
        decoration: const BoxDecoration(color: AppColors.bgColor),
        child: Column(
          children: [
            const SafeArea(bottom: false, child: TabletAdDetailsHeader()),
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
                          TabletShareBar(product: product),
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
                                  imageUrl:
                                      data.extractedImages.isNotEmpty
                                          ? data.extractedImages[0]
                                          : product.imageUrl,
                                ),
                                SizedBox(height: 16.sp),
                                AdTabs(
                                  selectedIndex: selectedTabIndex,
                                  onTabChanged: onTabChanged,
                                ),
                                SizedBox(height: 16.sp),
                                selectedTabIndex == 1
                                    ? AdDetailsSection(data: data)
                                    : AdDescription(data: data),
                                if (selectedTabIndex == 0) ...[
                                  SizedBox(height: 16.sp),
                                  SafetyTipsCard(
                                    reportedUserId: product.sellerId,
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
                                      builder:
                                          (context) => MapActionBottomSheet(
                                            location: product.location,
                                          ),
                                    );
                                  },
                                  product: product,
                                  data: data,
                                ),
                                SizedBox(height: 16.sp),
                                SellerProfileCard(
                                  userName: data?.seller?.name ?? "Seller",
                                  memberSince: data?.seller?.memberSince ?? '',
                                  listingCount:
                                      data?.seller?.totalListings ?? 0,
                                  isLive: data?.status == 'active',
                                  onTap: () {
                                    AuthGate.check(context, () {
                                      final sellerId = product.sellerId;
                                      if (sellerId.isNotEmpty) {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder:
                                                (_) => BlocProvider(
                                                  create:
                                                      (context) => di
                                                          .sl<
                                                            PublicProfileBloc
                                                          >()
                                                        ..add(
                                                          FetchPublicProfileEvent(
                                                            sellerId,
                                                          ),
                                                        ),
                                                  child:
                                                      const PublicProfileScreen(),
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
                                        onPressed: onCallTapped,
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
                                      child: ElevatedButton.icon(
                                        onPressed:
                                            isChatLoading ? null : onChatTapped,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              AppColors.primaryColor,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12.r,
                                            ),
                                          ),
                                        ),
                                        icon:
                                            isChatLoading
                                                ? SizedBox(
                                                  width: 20.sp,
                                                  height: 20.sp,
                                                  child:
                                                      const CircularProgressIndicator(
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
                                          style: AppTextStyles.buttonText4
                                              .copyWith(color: Colors.white),
                                        ),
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
                      AdRecommendedSection(adId: product.id),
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
}
