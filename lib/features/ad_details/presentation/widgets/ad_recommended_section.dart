import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/ad_details/presentation/bloc/recommended_ads_bloc/recommended_ads_bloc.dart';
import 'package:cell_it/features/ad_details/presentation/bloc/recommended_ads_bloc/recommended_ads_state.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/features/home/presentation/widgets/home_product_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdRecommendedSection extends StatelessWidget {
  final String adId;
  const AdRecommendedSection({super.key, required this.adId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecommendedAdsBloc, RecommendedAdsState>(
      builder: (context, state) {
        if (state is RecommendedAdsLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is RecommendedAdsError) {
          return Container(
            padding: EdgeInsets.all(16.h),
            color: Colors.red.withOpacity(0.1),
            child: Text(
              'API Error: ${state.message}',
              style: AppTextStyles.descriptions.copyWith(color: AppColors.errorTextColor),
            ),
          );
        } else if (state is RecommendedAdsLoaded) {
          if (state.ads.isEmpty) {
            return Container(
              padding: EdgeInsets.all(16.h),
              color: Colors.orange.withOpacity(0.1),
              child: Text(
                'API returned 0 recommended ads for this item.',
                style: AppTextStyles.descriptions.copyWith(color: Colors.orange[800]),
              ),
            );
          }

          final recommendedProducts = state.ads.map((ad) {
            return HomeProductData(
              id: ad.id,
              sellerId: ad.user.id,
              title: ad.aiAnalysis.suggestedTitle.isNotEmpty 
                  ? ad.aiAnalysis.suggestedTitle 
                  : 'No Title',
              price: '\$${ad.aiAnalysis.estimatedMarketPrice}',
              location: 'Available', // Adjust according to your real location data
              timeAgo: 'Recently',
              tag: ad.aiAnalysis.detectedCondition.isNotEmpty 
                  ? ad.aiAnalysis.detectedCondition.toUpperCase() 
                  : 'USED',
              imageUrl: ad.extractedImages.isNotEmpty
                  ? ApiUrl.resolveUrl(ad.extractedImages.first)
                  : AppImages.appIcon,
              videoUrl: ad.videoUrl,
            );
          }).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Recommended for you', style: AppTextStyles.labelText),
              SizedBox(height: 10.h),
              HomeProductGrid(
                products: recommendedProducts,
                visibilityKeyPrefix: 'recommended-ad-',
              ),
            ],
          );
        }

        return Container(
          padding: EdgeInsets.all(16.h),
          color: Colors.blue.withOpacity(0.1),
          child: Text(
            'API State: Initial (Waiting to fetch...)',
            style: AppTextStyles.descriptions.copyWith(color: Colors.blue[800]),
          ),
        );
      },
    );
  }
}
