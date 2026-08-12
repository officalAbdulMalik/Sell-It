import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/home/presentation/pages/feed_ad_detail_screen.dart';
import 'package:cell_it/core/utils/price_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductInfoCard extends StatelessWidget {
  final FeedItemModel ad;

  const ProductInfoCard({super.key, required this.ad});

  @override
  Widget build(BuildContext context) {
    final ai = ad.aiAnalysis;
    final title = ai?.suggestedTitle.isNotEmpty == true
        ? ai!.suggestedTitle
        : 'Advertisement';
    final price = ai?.estimatedMarketPrice != null
        ? formatPrice(ai!.estimatedMarketPrice)
        : 'Contact for Price';
    final category = ai?.category.isNotEmpty == true ? ai!.category : 'Other';
    final imageUrl = ad.extractedImages.isNotEmpty
        ? ApiUrl.resolveUrl(ad.extractedImages.first)
        : '';

    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: imageUrl,
                    width: 62,
                    height: 62,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: AppColors.bgColor,
                      width: 62,
                      height: 62,
                    ),
                    errorWidget: (context, url, error) => Image.asset(
                      AppImages.gradientCar,
                      width: 62,
                      height: 62,
                      fit: BoxFit.cover,
                    ),
                  )
                : Image.asset(
                    AppImages.gradientCar,
                    width: 62,
                    height: 62,
                    fit: BoxFit.cover,
                  ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: AppTextStyles.title4.copyWith(
                    color: AppColors.chatIconColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        price,
                        style: AppTextStyles.title4.copyWith(
                          color: AppColors.stepperTextColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 8),
                    Flexible(
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.colorWith10Opacity,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          category,
                          style: AppTextStyles.cardText3.copyWith(
                            color: AppColors.stepperTextColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: 12),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      FeedAdDetailScreen(id: ad.id, previewItem: ad),
                ),
              );
            },
            child: Container(
              height: 30,
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.colorWith10Opacity,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.colorWith10Opacity),
              ),
              child: Text(
                'View Ad',
                style: AppTextStyles.buttonText2.copyWith(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
