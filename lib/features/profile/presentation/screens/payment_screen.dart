import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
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
      appBar: AppBar(
        backgroundColor: AppColors.whiteColor,
        elevation: 0,
        leading: IconButton(
          icon: Image.asset(AppImages.arrowleft, width: 24.w, height: 24.w),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Payment',
          style: AppTextStyles.labelText1.copyWith(
            color: AppColors.blackTextColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order Info Card
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: AppColors.whiteColor,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: AppColors.borderOutlineColor),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: AppColors.containercolor,
                        borderRadius: BorderRadius.circular(12.r),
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
                            'Increase Ad Limit',
                            style: AppTextStyles.title8.copyWith(
                              fontSize: 13.sp,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Add 10 more ads to your  account',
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
              SizedBox(height: 28.h),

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
