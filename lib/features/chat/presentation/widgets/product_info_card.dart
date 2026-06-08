import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductInfoCard extends StatelessWidget {
  const ProductInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90.h,
      margin: EdgeInsets.all(16.w),
      padding: EdgeInsets.all(12.w),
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
            borderRadius: BorderRadius.circular(10.r),
            child: Image.asset(
              AppImages.gradientCar,
              width: 62.w,
              height: 62.w,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'iPhone 14 Pro 256GB',
                  style: AppTextStyles.title4.copyWith(
                    color: AppColors.chatIconColor,
                  ),
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Text(
                      'Rs 850',
                      style: AppTextStyles.title4.copyWith(
                        color: AppColors.stepperTextColor,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.colorWith10Opacity,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        'Electronics',
                        style: AppTextStyles.cardText3.copyWith(
                          color: AppColors.stepperTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            height: 30.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: AppColors.colorWith10Opacity,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: AppColors.colorWith10Opacity),
            ),
            child: Text(
              'View Ad',
              style: AppTextStyles.buttonText2.copyWith(fontSize: 12.sp),
            ),
          ),
        ],
      ),
    );
  }
}
