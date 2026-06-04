import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/widgets/bottom_sheets/map_action_bottom_sheet.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/features/ad_details/data/models/ad_details_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdInfoHeader extends StatelessWidget {
  final HomeProductData product;
  final AdDetailsModel? data;

  const AdInfoHeader({super.key, required this.product, this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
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
                  data != null ? 'Rs ${data!.estimatedMarketPrice}' : product.price,
                  style: AppTextStyles.title.copyWith(
                    fontSize: 29.sp,
                    color: AppColors.blackTextColor,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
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
          SizedBox(height: 5.h),
          Text(
            data != null ? data!.suggestedTitle : product.title,
            style: AppTextStyles.title2.copyWith(fontSize: 16.sp),
          ),
          SizedBox(height: 12.h),
          GestureDetector(
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const MapActionBottomSheet(),
              );
            },
            child: Row(
              children: [
                Image.asset(AppImages.locationIcon, height: 18.h, width: 18.w),
                SizedBox(width: 4.w),
                Text(product.location, style: AppTextStyles.cardText3),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.stepperTextColor,
                  size: 20.sp,
                ),
                const Spacer(),
                Text(product.timeAgo, style: AppTextStyles.cardText3),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
