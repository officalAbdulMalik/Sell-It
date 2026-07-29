import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/custom_app_bar.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/profile/presentation/widgets/payment_screen_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: CustomAppBar(title: 'Payment'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 19.h),
              // Order Info Card
              Container(
                padding: EdgeInsets.only(
                  left: 16.w,
                  right: 16.w,
                  top: 22.h,
                  bottom: 22.h,
                ),
                decoration: BoxDecoration(
                  color: AppColors.whiteColor,
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.blackColor.withValues(alpha: 0.07),
                      blurRadius: 10.r,
                      spreadRadius: 0,
                      offset: const Offset(0, 2),
                    ),
                  ],
                  // border: Border.all(color: AppColors.borderOutlineColor),
                ),
                child: Row(
                  children: [
                    Container(
                      alignment: Alignment.center,
                      height: 45.h,
                      width: 45.w,
                      //  padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: AppColors.containercolor,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Image.asset(
                        AppImages.increaseLimit,
                        height: 22.h,
                        width: 22.w,
                      ),
                    ),
                    SizedBox(width: 19.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Standard Boost',
                            style: AppTextStyles.title8.copyWith(
                              fontSize: 13.sp,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'iPhone 14 Pro 256GB',
                            style: AppTextStyles.bodyMedium15.copyWith(
                              fontSize: 11.sp,
                              color: AppColors.profileSubtitleColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Rs 1,000',
                      style: AppTextStyles.title9.copyWith(fontSize: 14.sp),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),

              Text(
                'Choose Payment Method',
                style: AppTextStyles.title8.copyWith(
                  fontSize: 12.sp,
                  color: AppColors.blackColor,
                ),
              ),
              SizedBox(height: 10.h),

              // Web Payment Card
              const WebPaymentCard(),
              SizedBox(height: 10.h),

              // OR Divider
              Row(
                children: [
                  const Expanded(
                    child: Divider(color: AppColors.profileSubtitleColor),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    child: Text(
                      'OR',
                      style: AppTextStyles.profileSubtitle.copyWith(
                        fontSize: 12.sp,
                        color: AppColors.profileSubtitleColor,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Divider(color: AppColors.profileSubtitleColor),
                  ),
                ],
              ),
              SizedBox(height: 10.h),

              // In-App Payment Card
              const InAppPaymentCard(),
              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }
}
