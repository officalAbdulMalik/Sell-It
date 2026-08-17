import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/core/widgets/universal_product_card.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/features/ad_details/presentation/pages/ad_details_screen.dart';
import 'package:cell_it/features/profile/data/models/public_profile_model.dart';
import 'package:flutter/material.dart';
import 'package:cell_it/configs/styles/app_layout.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/price_formatter.dart';
import 'package:cell_it/core/utils/date_formatter.dart';

class AllListingsScreen extends StatelessWidget {
  final String title;
  final List<ListingData> listings;
  final String address;

  const AllListingsScreen({
    super.key,
    required this.title,
    required this.listings,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        title: Text(title, style: AppTextStyles.title2),
        backgroundColor: AppColors.whiteColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.blackColor),
      ),
      body: listings.isEmpty
          ? Center(
              child: Text(
                'No listings found',
                style: AppTextStyles.profileSubtitle,
              ),
            )
          : GridView.builder(
              padding: EdgeInsets.all(16.w),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12.w,
                mainAxisSpacing: 12.h,
                childAspectRatio: AppLayout.adGridAspectRatio,
              ),
              itemCount: listings.length,
              itemBuilder: (context, index) {
                final item = listings[index];
                return UniversalProductCard(
                  id: item.id ?? '',
                  title: item.aiAnalysis?.suggestedTitle ?? 'No Title',
                  price: formatPrice(item.aiAnalysis?.estimatedMarketPrice),
                  location: address,
                  timeAgo: DateFormatter.formatTimeAgo(item.createdAt),
                  tag: title.toLowerCase().contains('sold') ? 'SOLD' : 'NEW',
                  imageUrl: (item.thumbnailUrl != null && item.thumbnailUrl!.isNotEmpty)
                      ? ApiUrl.resolveUrl(item.thumbnailUrl!)
                      : (item.extractedImages?.isNotEmpty == true
                          ? ApiUrl.resolveUrl(item.extractedImages!.first)
                          : AppImages.notfound),
                  videoUrl: item.videoUrl,
                  rawItem: item, // Passing raw ListingData (which might need adapter in favorites if not handled)
                  onTap: () {
                    // Create dummy HomeProductData to pass to specific ad screen
                    final product = HomeProductData(
                      id: item.id ?? '',
                      title: item.aiAnalysis?.suggestedTitle ?? 'No Title',
                      price: formatPrice(item.aiAnalysis?.estimatedMarketPrice),
                      location: address,
                      timeAgo: DateFormatter.formatTimeAgo(item.createdAt),
                      tag: title.toLowerCase().contains('sold') ? 'SOLD' : 'NEW',
                      imageUrl: (item.thumbnailUrl != null && item.thumbnailUrl!.isNotEmpty)
                          ? ApiUrl.resolveUrl(item.thumbnailUrl!)
                          : (item.extractedImages?.isNotEmpty == true
                              ? ApiUrl.resolveUrl(item.extractedImages!.first)
                              : AppImages.notfound),
                      videoUrl: item.videoUrl,
                    );
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute(
                        builder: (_) => SpecificAdsScreen(product: product),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
