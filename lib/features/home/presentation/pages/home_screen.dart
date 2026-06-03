import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/home/presentation/widgets/home_banner_carousel.dart';
import 'package:cell_it/features/home/presentation/widgets/home_categories_section.dart';
import 'package:cell_it/features/home/presentation/widgets/home_location_row.dart';
import 'package:cell_it/features/home/presentation/widgets/home_product_grid.dart';
import 'package:cell_it/features/home/presentation/widgets/home_top_bar.dart';
import 'package:cell_it/features/home/presentation/widgets/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: const HomeTopBar(),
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
            const HomeLocationRow(),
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
