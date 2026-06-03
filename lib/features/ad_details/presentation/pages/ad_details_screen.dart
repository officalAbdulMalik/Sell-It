import 'package:cell_it/configs/color/colors.dart';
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
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdDetailsScreen extends StatefulWidget {
  final HomeProductData product;

  const AdDetailsScreen({super.key, required this.product});

  @override
  State<AdDetailsScreen> createState() => _AdDetailsScreenState();
}

class _AdDetailsScreenState extends State<AdDetailsScreen> {
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AdDetailsAppBar(product: widget.product),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdMediaCarousel(imageUrl: widget.product.imageUrl),
            SizedBox(height: 16.h),
            AdInfoHeader(product: widget.product),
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
            _buildTabContent(),
            if (_selectedTabIndex == 0) ...[
              SizedBox(height: 10.h),
              const SellerProfileCard(),
              SizedBox(height: 10.h),
              const SafetyTipsCard(),
            ],
            SizedBox(height: 10.h),
            const AdRecommendedSection(),
            // Adding a bottom spacer so content isn't hidden behind the fixed bottom bar
            SizedBox(height: 100.h),
          ],
        ),
      ),
      bottomNavigationBar: const AdDetailsBottomBar(),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTabIndex) {
      case 0:
        return const AdDescription();
      case 1:
        return const AdDetailsSection();
      case 2:
        return const AdPhotosSection();
      default:
        return const AdDescription();
    }
  }
}
