import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/custom_app_bar.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/promote_ad/promote_ad_product_card.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/promote_ad/promote_package_card.dart';
import 'package:cell_it/features/profile/presentation/screens/payment_screen.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/responsive.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Package definitions (static data)
// ─────────────────────────────────────────────────────────────────────────────
final List<PromotePackageData> _packages = [
  PromotePackageData(
    title: 'Basic Boost',
    subtitle: '3 days · ~2,000 users',
    price: 'Rs 299',
    features: ['Search ranking boost', 'Featured badge', 'Email notification'],
    imagePath: AppImages.basicboot,
    imageContainerColor: AppColors.reactoveColor,
    buttonColor: AppColors.reactoveColor,
    buttonTextColor: AppColors.greenColor,
    borderColor: AppColors.greenColor,
    isOutlinedButton: true,
  ),
  PromotePackageData(
    title: 'Standard Boost',
    subtitle: '7 days · ~5,000 users',
    price: 'Rs 549',
    features: ['Everything in Basic', 'Homepage exposure', 'Priority Listing'],
    imagePath: AppImages.standardboost,
    imageContainerColor: AppColors.containercolor,
    buttonColor: AppColors.primaryColor,
    buttonTextColor: AppColors.whiteColor,
    borderColor: AppColors.stepperTextColor,
    isMostPopular: true,
    isOutlinedButton: false,
  ),
  PromotePackageData(
    title: 'Featured Listing',
    subtitle: '14 days · ~12,000 users',
    price: 'Rs 999',
    features: ['Everything in Standard', 'Top Search', 'Category Spotlight'],
    imagePath: AppImages.featurelisting,
    imageContainerColor: AppColors.boostColor,
    buttonColor: AppColors.boostColor,
    buttonTextColor: AppColors.boostBorderColor,
    borderColor: AppColors.boostBorderColor,
    isOutlinedButton: true,
  ),
  PromotePackageData(
    title: 'Spotlight',
    subtitle: '30 days · ~25,000 users',
    price: 'Rs 1499',
    features: [
      'Everything in Featured',
      '10 extra listing to post',
      'Dedicated Support',
    ],
    imagePath: AppImages.spotlight,
    imageContainerColor: AppColors.spotlightColor,
    buttonColor: AppColors.spotlightColor,
    buttonTextColor: AppColors.spotlightBorderColor,
    borderColor: AppColors.spotlightBorderColor,
    isOutlinedButton: true,
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
class PromoteAdScreen extends StatefulWidget {
  final MyAdModel ad;

  const PromoteAdScreen({super.key, required this.ad});

  @override
  State<PromoteAdScreen> createState() => _PromoteAdScreenState();
}

class _PromoteAdScreenState extends State<PromoteAdScreen> {
  int _selectedIndex = 1; // default: Standard Boost (most popular)

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: const CustomAppBar(title: 'Promote Ad'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: 16.sp,
                vertical: 16.sp,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Ad card ───────────────────────────────────────────────────
                  PromoteAdProductCard(ad: widget.ad),
                  SizedBox(height: 10.sp),

                  // ── Section title ─────────────────────────────────────────────
                  Text(
                    'Choose Your Package',
                    style: AppTextStyles.title3.copyWith(
                      color: AppColors.blackColor,
                    ),
                  ),
                  SizedBox(height: 10.sp),

                  // ── Package cards list ────────────────────────────────────────
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _packages.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, // 2 columns exactly, as requested
                      crossAxisSpacing: isTablet ? 8.sp : 12.sp,
                      mainAxisSpacing: isTablet ? 8.sp : 12.sp,
                      childAspectRatio: isTablet ? 0.80 : 0.50,
                    ),
                    itemBuilder: (context, index) {
                      return PromotePackageCard(
                        data: _packages[index],
                        isSelected: _selectedIndex == index,
                        onTap: () => setState(() => _selectedIndex = index),
                        onBoostTap: () =>
                            PersistentNavBarNavigator.pushNewScreen(
                              context,
                              screen: const PaymentScreen(),
                              withNavBar: false,
                            ),
                      );
                    },
                  ),
                  SizedBox(height: 20.sp),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
