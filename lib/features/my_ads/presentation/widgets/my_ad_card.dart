import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/ad_details/presentation/pages/ad_details_screen.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MyAdCard extends StatelessWidget {
  final MyAdModel ad;

  const MyAdCard({super.key, required this.ad});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final product = HomeProductData(
          id: ad.assessmentId,
          title: ad.suggestedTitle,
          price: 'N/A', // Price might not be estimated yet
          location: 'N/A',
          timeAgo: _formatDate(ad.createdAt),
          tag: ad.category,
          imageUrl: ad.extractedImages.isNotEmpty
              ? ad.extractedImages.first
              : '', // Handle empty image
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SpecificAdsScreen(product: product),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.titleTextColor.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: ad.extractedImages.isNotEmpty
                  ? Image.network(
                      ad.extractedImages.first,
                      height: 80.h,
                      width: 80.w,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 80.h,
                        width: 80.w,
                        color: Colors.grey[200],
                        child: Icon(Icons.image_not_supported,
                            color: Colors.grey),
                      ),
                    )
                  : Container(
                      height: 80.h,
                      width: 80.w,
                      color: Colors.grey[200],
                      child: Icon(Icons.image_not_supported, color: Colors.grey),
                    ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ad.suggestedTitle,
                    style: AppTextStyles.title2.copyWith(
                      color: AppColors.titleTextColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Condition: ${ad.detectedCondition}',
                    style: AppTextStyles.descriptions.copyWith(
                      color: AppColors.timeTextColor,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: AppColors.stepperTextColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Text(
                          ad.status.toUpperCase(),
                          style: AppTextStyles.bodyMedium17.copyWith(
                            color: AppColors.stepperTextColor,
                            fontSize: 10.sp,
                          ),
                        ),
                      ),
                      Text(
                        _formatDate(ad.createdAt),
                        style: AppTextStyles.descriptions.copyWith(
                          fontSize: 10.sp,
                          color: AppColors.timeTextColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}
