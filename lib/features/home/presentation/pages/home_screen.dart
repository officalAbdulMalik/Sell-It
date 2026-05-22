import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/widgets/bottom_sheets/locations_bottom_sheet.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/home/presentation/widgets/home_banner_carousel.dart';
import 'package:cell_it/features/home/presentation/widgets/home_categories_section.dart';
import 'package:cell_it/features/home/presentation/widgets/home_product_grid.dart';
import 'package:cell_it/features/home/presentation/widgets/home_top_bar.dart';
import 'package:cell_it/features/home/presentation/widgets/section_header.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: const HomeTopBar(),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryColor,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateListingScreen(),
            ),
          );
        },
        icon: Icon(Icons.add, color: AppColors.whiteColor, size: 20.sp),
        label: Text(
          'Sell',
          style: AppTextStyles.buttonText.copyWith(color: AppColors.whiteColor),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 130.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomSearchTextField(
              imagePath: AppImages.searchIcon,
              searchController: TextEditingController(),
            ),
            SizedBox(height: 15.h),
            //location
            GestureDetector(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const LocationsBottomSheet(),
                );
              },
              child: Row(
                children: [
                  Image.asset(
                    AppImages.locationIcon,
                    width: 12.w,
                    height: 12.h,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Peshawar, Pakistan',
                    style: AppTextStyles.buttonText.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.blackTextColor,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18.sp,
                    color: AppColors.primaryColor,
                  ),
                ],
              ),
            ),
            SizedBox(height: 15.h),

            HomeBannerCarousel(),
            HomeCategoriesSection(),
            SectionHeader(title: 'Recently Viewed'),
            SizedBox(height: 12.h),
            HomeProductGrid(products: _recentlyViewedProducts),
            SizedBox(height: 18.h),
            SectionHeader(title: 'Popular Products'),
            SizedBox(height: 12.h),
            HomeProductGrid(products: _popularProducts),
            SizedBox(height: 18.h),
            SectionHeader(title: 'Mobile Phones'),
            SizedBox(height: 12.h),
            HomeProductGrid(products: _mobilePhoneProducts),
            SizedBox(height: 18.h),
            SectionHeader(title: 'Cars'),
            SizedBox(height: 12.h),
            HomeProductGrid(products: _mobilePhoneProducts),
            SizedBox(height: 18.h),
            SectionHeader(title: 'Property'),
            SizedBox(height: 12.h),
            HomeProductGrid(products: _mobilePhoneProducts),
            SizedBox(height: 18.h),
            SectionHeader(title: 'Bikes & Motorcycles'),
            SizedBox(height: 12.h),
            HomeProductGrid(products: _mobilePhoneProducts),
            SizedBox(height: 18.h),
            SectionHeader(title: 'Electronics & Appliances'),
            SizedBox(height: 12.h),
            HomeProductGrid(products: _mobilePhoneProducts),
            SizedBox(height: 18.h),
          ],
        ),
      ),
    );
  }
}

const List<HomeProductData> _recentlyViewedProducts = [
  HomeProductData(
    title: 'Mid-Century Lounge\nChair',
    price: 'Rs 1,240',
    location: 'Austin, TX',
    timeAgo: '5h ago',
    tag: 'NEW',
    imageUrl: AppImages.banner,
  ),
  HomeProductData(
    title: 'Mid-Century Lounge\nChair',
    price: 'Rs 1,240',
    location: 'Austin, TX',
    timeAgo: '5h ago',
    tag: 'USED',
    imageUrl: AppImages.banner,
  ),
];

const List<HomeProductData> _popularProducts = [
  HomeProductData(
    title: 'Mid-Century Lounge\nChair',
    price: 'Rs 1,240',
    location: 'Austin, TX',
    timeAgo: '5h ago',
    tag: 'NEW',
    imageUrl: AppImages.banner,
  ),
  HomeProductData(
    title: 'Mid-Century Lounge\nChair',
    price: 'Rs 1,240',
    location: 'Austin, TX',
    timeAgo: '5h ago',
    tag: 'USED',
    imageUrl: AppImages.banner,
  ),
];

const List<HomeProductData> _mobilePhoneProducts = [
  HomeProductData(
    title: 'Mid-Century Lounge\nChair',
    price: 'Rs 1,240',
    location: 'Austin, TX',
    timeAgo: '5h ago',
    tag: 'NEW',
    imageUrl: AppImages.banner,
  ),
  HomeProductData(
    title: 'Mid-Century Lounge\nChair',
    price: 'Rs 1,240',
    location: 'Austin, TX',
    timeAgo: '5h ago',
    tag: 'USED',
    imageUrl: AppImages.banner,
  ),
];
