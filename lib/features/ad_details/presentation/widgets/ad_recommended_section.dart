import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/features/home/presentation/widgets/home_product_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdRecommendedSection extends StatelessWidget {
  const AdRecommendedSection({super.key});

  @override
  Widget build(BuildContext context) {
    final List<HomeProductData> recommendedProducts = [
      const HomeProductData(
        title: 'Mid-Century Lounge Chair',
        price: 'Rs 1,240',
        location: 'Austin, TX',
        timeAgo: '5h ago',
        tag: 'NEW',
        imageUrl: AppImages
            .banner, // Dummy image since product specific image isn't available
      ),
      const HomeProductData(
        title: 'Mid-Century Lounge Chair',
        price: 'Rs 1,240',
        location: 'Austin, TX',
        timeAgo: '5h ago',
        tag: 'USED',
        imageUrl: AppImages.banner,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recommended for you',
          style: AppTextStyles.title2.copyWith(fontSize: 16.sp),
        ),
        SizedBox(height: 16.h),
        HomeProductGrid(products: recommendedProducts),
      ],
    );
  }
}
