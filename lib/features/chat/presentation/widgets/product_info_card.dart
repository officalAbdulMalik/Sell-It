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
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class ProductInfoCard extends StatelessWidget {
  final FeedItemModel ad;

  const ProductInfoCard({super.key, required this.ad});

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    final ai = ad.aiAnalysis;
    final title = ai?.suggestedTitle.isNotEmpty == true
        ? ai!.suggestedTitle
        : context.l10n.advertisement;
    final price = ai?.estimatedMarketPrice != null
        ? formatPrice(ai!.estimatedMarketPrice)
        : context.l10n.contactForPrice;
    final category = ai?.category.isNotEmpty == true
        ? ai!.category
        : context.l10n.catOther;
    final imageUrl = ad.firstImage.isNotEmpty
        ? ApiUrl.resolveUrl(ad.firstImage)
        : '';

    final imgSize = isTablet ? 60.sp : 62.sp;

    return Container(
      margin: EdgeInsets.all(isTablet ? 12.sp : 16.sp),
      padding: EdgeInsets.all(isTablet ? 12.sp : 12.sp),
      decoration: BoxDecoration(
        color: isTablet ? const Color(0xFFF9FAFB) : AppColors.whiteColor,
        borderRadius: BorderRadius.circular(isTablet ? 14.r : 20.r),
        border: isTablet ? Border.all(color: const Color(0xFFE5E7EB)) : null,
        boxShadow: isTablet
            ? []
            : [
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
            borderRadius: BorderRadius.circular(10.r),
            child: imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: imageUrl,
                    width: imgSize,
                    height: imgSize,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: AppColors.bgColor,
                      width: imgSize,
                      height: imgSize,
                    ),
                    errorWidget: (context, url, error) => Image.asset(
                      AppImages.gradientCar,
                      width: imgSize,
                      height: imgSize,
                      fit: BoxFit.cover,
                    ),
                  )
                : Image.asset(
                    AppImages.gradientCar,
                    width: imgSize,
                    height: imgSize,
                    fit: BoxFit.cover,
                  ),
          ),
          SizedBox(width: isTablet ? 12.sp : 10.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: AppTextStyles.title4.copyWith(
                    color: AppColors.chatIconColor,
                    fontSize: isTablet ? 14.sp : 14.sp,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2.sp),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        price,
                        style: AppTextStyles.title4.copyWith(
                          color: AppColors.stepperTextColor,
                          fontSize: isTablet ? 14.sp : 14.sp,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 6.sp),
                    Flexible(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 8.sp : 8.sp,
                          vertical: isTablet ? 4.sp : 4.sp,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.colorWith10Opacity,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          category,
                          style: AppTextStyles.cardText3.copyWith(
                            color: AppColors.stepperTextColor,
                            fontSize: isTablet ? 11.sp : 11.sp,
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
          SizedBox(width: isTablet ? 12.sp : 12.sp),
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
              height: isTablet ? 36.sp : 30.sp,
              padding: EdgeInsets.symmetric(
                horizontal: isTablet ? 14.sp : 16.sp,
                vertical: isTablet ? 6.sp : 6.sp,
              ),
              decoration: BoxDecoration(
                color: AppColors.colorWith10Opacity,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: AppColors.colorWith10Opacity),
              ),
              alignment: Alignment.center,
              child: Text(
                context.l10n.viewAd,
                style: AppTextStyles.buttonText2.copyWith(
                  fontSize: isTablet ? 12.sp : 12.sp,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
