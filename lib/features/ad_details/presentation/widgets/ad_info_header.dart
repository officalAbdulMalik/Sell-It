import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/features/ad_details/data/models/ad_details_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:cell_it/core/utils/price_formatter.dart';

class AdInfoHeader extends StatelessWidget {
  final HomeProductData product;
  final AdDetailsModel? data;
  final VoidCallback ontap;

  const AdInfoHeader({
    super.key,
    required this.product,
    this.data,
    required this.ontap,
  });

  String _getFormattedDate() {
    if (data != null && data!.createdAt.isNotEmpty) {
      try {
        final date = DateTime.parse(data!.createdAt);
        return DateFormat('dd MMM, yyyy').format(date);
      } catch (e) {
        return product.timeAgo;
      }
    }
    return product.timeAgo;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 16.sp),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  data != null
                      ? formatPrice(data!.estimatedMarketPrice)
                      : product.price,
                  style: AppTextStyles.title.copyWith(
                    fontSize: 29.sp,
                    color: AppColors.blackTextColor,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 4.sp),
                decoration: BoxDecoration(
                  color: AppColors.stepperTextColor, // Indigo blue
                  borderRadius: BorderRadius.circular(999.r),
                ),
                child: Text(
                  product.tag.toUpperCase(),
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 8.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.whiteColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 5.sp),
          Text(
            data != null ? data!.suggestedTitle : product.title,
            style: AppTextStyles.title2.copyWith(fontSize: 16.sp),
          ),
          SizedBox(height: 12.sp),
          GestureDetector(
            onTap: ontap,
            child: Row(
              children: [
                Image.asset(AppImages.locationIcon, height: 18.sp, width: 18.sp),
                SizedBox(width: 4.sp),
                Expanded(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          "peshawr pakistan usa canada indai fld",
                          style: AppTextStyles.cardText3,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.stepperTextColor,
                        size: 20.sp,
                      ),
                    ],
                  ),
                ),
                Text(_getFormattedDate(), style: AppTextStyles.cardText3),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
