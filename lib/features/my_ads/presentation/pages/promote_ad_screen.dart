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
import 'package:cell_it/features/home/presentation/widgets/home_top_bar.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/home/presentation/widgets/tablet_navigation_bar.dart';
import 'package:cell_it/features/navigation/presentation/pages/main_navigation_screen.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';
import 'package:cell_it/core/localization/app_locale.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Package definitions (static data)
// ─────────────────────────────────────────────────────────────────────────────
List<PromotePackageData> get _packages => [
  PromotePackageData(
    title: AppLocale.tr.basicBoost,
    subtitle: AppLocale.tr.boostDaysUsers(3, '2,000'),
    price: 'Rs 299',
    features: [
      AppLocale.tr.searchRankingBoost,
      AppLocale.tr.featuredBadge,
      AppLocale.tr.emailNotification,
    ],
    imagePath: AppImages.basicboot,
    imageContainerColor: AppColors.reactoveColor,
    buttonColor: AppColors.reactoveColor,
    buttonTextColor: AppColors.greenColor,
    borderColor: AppColors.greenColor,
    isOutlinedButton: true,
  ),
  PromotePackageData(
    title: AppLocale.tr.standardBoost,
    subtitle: AppLocale.tr.boostDaysUsers(7, '5,000'),
    price: 'Rs 549',
    features: [
      AppLocale.tr.everythingInBasic,
      AppLocale.tr.homepageExposure,
      AppLocale.tr.priorityListing,
    ],
    imagePath: AppImages.standardboost,
    imageContainerColor: AppColors.containercolor,
    buttonColor: AppColors.primaryColor,
    buttonTextColor: AppColors.whiteColor,
    borderColor: AppColors.stepperTextColor,
    isMostPopular: true,
    isOutlinedButton: false,
  ),
  PromotePackageData(
    title: AppLocale.tr.featuredListing,
    subtitle: AppLocale.tr.boostDaysUsers(14, '12,000'),
    price: 'Rs 999',
    features: [
      AppLocale.tr.everythingInStandard,
      AppLocale.tr.topSearch,
      AppLocale.tr.categorySpotlight,
    ],
    imagePath: AppImages.featurelisting,
    imageContainerColor: AppColors.boostColor,
    buttonColor: AppColors.boostColor,
    buttonTextColor: AppColors.boostBorderColor,
    borderColor: AppColors.boostBorderColor,
    isOutlinedButton: true,
  ),
  PromotePackageData(
    title: AppLocale.tr.spotlight,
    subtitle: AppLocale.tr.boostDaysUsers(30, '25,000'),
    price: 'Rs 1499',
    features: [
      AppLocale.tr.everythingInFeatured,
      AppLocale.tr.extraListingsToPost,
      AppLocale.tr.dedicatedSupport,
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

    if (isTablet) {
      return Scaffold(
        backgroundColor: AppColors.bgColor,
        body: SafeArea(
          child: Column(
            children: [
              // ── Tablet Header ───────────────────────────────────────────────
              Container(
                color: Colors.white,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const HomeTopBar(),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.sp),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(height: 12.sp),
                          CustomSearchTextField(
                            imagePath: AppImages.searchIcon,
                            searchController: TextEditingController(),
                            readOnly: true,
                            hintText: context.l10n.searchForProducts,
                            onTap: () {},
                          ),
                          SizedBox(height: 12.sp),
                          TabletNavigationBar(
                            activeIndex: 2,
                            onHomeTap: () {
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (_) => const MainNavigationScreen(
                                    initialIndex: 0,
                                  ),
                                ),
                                (route) => false,
                              );
                            },
                            onChatTap: () {
                              AuthGate.check(context, () {
                                Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute(
                                    builder: (_) => const MainNavigationScreen(
                                      initialIndex: 1,
                                    ),
                                  ),
                                  (route) => false,
                                );
                              });
                            },
                            onMyAdsTap: () {
                              AuthGate.check(context, () {
                                Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute(
                                    builder: (_) => const MainNavigationScreen(
                                      initialIndex: 3,
                                    ),
                                  ),
                                  (route) => false,
                                );
                              });
                            },
                            onSellTap: () {
                              AuthGate.check(context, () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const CreateListingScreen(),
                                  ),
                                );
                              });
                            },
                          ),
                          SizedBox(height: 12.sp),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // ── Content ─────────────────────────────────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.sp,
                    vertical: 14.sp,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Back Button & Title ─────────────────────────────────
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: Image.asset(
                              AppImages.arrowleft,
                              matchTextDirection: true,
                              width: 24.sp,
                              height: 24.sp,
                            ),
                          ),
                          SizedBox(width: 12.sp),
                          Text(
                            context.l10n.promoteAd,
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.blackTextColor,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.sp),

                      // ── Ad card ─────────────────────────────────────────────
                      PromoteAdProductCard(ad: widget.ad),
                      SizedBox(height: 18.sp),

                      // ── Section title ───────────────────────────────────────
                      Text(
                        context.l10n.chooseYourPackage,
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.blackTextColor,
                        ),
                      ),
                      SizedBox(height: 14.sp),

                      // ── 2x2 Grid on tablet ──────────────────────────────────
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _packages.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16.sp,
                          mainAxisSpacing: 16.sp,
                          childAspectRatio: 1.28,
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
                      SizedBox(height: 24.sp),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: CustomAppBar(title: context.l10n.promoteAd),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.sp, 16.sp, 16.sp, 120.sp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Ad card ───────────────────────────────────────────────────
                  PromoteAdProductCard(ad: widget.ad),
                  SizedBox(height: 10.sp),

                  // ── Section title ─────────────────────────────────────────────
                  Text(
                    context.l10n.chooseYourPackage,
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
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.50,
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
