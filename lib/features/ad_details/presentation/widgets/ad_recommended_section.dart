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
import 'package:cell_it/core/utils/price_formatter.dart';

import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class AdRecommendedSection extends StatelessWidget {
  final String adId;
  const AdRecommendedSection({super.key, required this.adId});

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    return BlocBuilder<RecommendedAdsBloc, RecommendedAdsState>(
      builder: (context, state) {
        if (state is RecommendedAdsLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is RecommendedAdsError) {
          print('AdRecommendedSection Error: ${state.message}');
          return Container(
            padding: EdgeInsets.all(16.sp),
            alignment: Alignment.center,
            child: Text(
              context.l10n.errorWithMessage(state.message),
              style: AppTextStyles.descriptions.copyWith(
                color: AppColors.errorTextColor,
                fontSize: isTablet ? 14.sp : null,
              ),
              textAlign: TextAlign.center,
            ),
          );
        } else if (state is RecommendedAdsLoaded) {
          if (state.ads.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(16.sp),
                child: Text(
                  context.l10n.noRecommendedAds,
                  style: AppTextStyles.descriptions.copyWith(
                    color: AppColors.cardLightTextColor,
                    fontSize: isTablet ? 14.sp : 14.sp,
                  ),
                ),
              ),
            );
          }

          final recommendedProducts = state.ads.map((ad) {
            return HomeProductData(
              id: ad.id,
              sellerId: ad.user.id,
              title: ad.aiAnalysis.suggestedTitle.isNotEmpty
                  ? ad.aiAnalysis.suggestedTitle
                  : context.l10n.noTitle,
              price: formatPrice(ad.aiAnalysis.estimatedMarketPrice),
              location: ad.location,
              address: ad.address,
              timeAgo: ad.timeAgo,
              tag: ad.aiAnalysis.detectedCondition.isNotEmpty
                  ? ad.aiAnalysis.detectedCondition.toUpperCase()
                  : 'USED',
              imageUrl: ad.firstImage.isNotEmpty
                  ? ApiUrl.resolveUrl(ad.firstImage)
                  : AppImages.notfound,
              videoUrl: ad.videoUrl,
            );
          }).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.recommendedForYou,
                style: AppTextStyles.labelText.copyWith(
                  fontSize: isTablet ? 16.sp : 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: isTablet ? 14.sp : 10.sp),
              HomeProductGrid(
                products: recommendedProducts,
                visibilityKeyPrefix: 'recommended-ad-',
              ),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
