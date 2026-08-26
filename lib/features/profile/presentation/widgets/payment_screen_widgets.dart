import 'dart:io';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/profile/presentation/screens/payment_success_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/payment_failed_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WebPaymentCard extends StatelessWidget {
  const WebPaymentCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderOutlineColor, width: 2),
      ),
      child: Column(
        children: [
          // Green Banner
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 7.sp, horizontal: 14.sp),
            decoration: BoxDecoration(
              color: AppColors.greenColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
            ),
            child: Row(
              children: [
                Icon(Icons.check, color: AppColors.whiteColor, size: 14.sp),
                SizedBox(width: 5.sp),
                Text(
                  'RECOMMENDED · SAVE 20%',
                  style: AppTextStyles.bodyMedium15.copyWith(
                    fontSize: 11.sp,
                    color: AppColors.whiteColor,
                  ),
                ),
              ],
            ),
          ),
          // Body
          Padding(
            padding: EdgeInsets.all(14.sp),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pay via website',
                  style: AppTextStyles.title8.copyWith(
                    color: AppColors.blackColor,
                  ),
                ),
                SizedBox(height: 5.sp),
                Text(
                  'Complete your payment on our secure web page — no extra charges.',
                  style: AppTextStyles.profileSubtitle.copyWith(
                    fontSize: 12.sp,
                    color: AppColors.profileSubtitleColor,
                  ),
                ),
                SizedBox(height: 12.sp),
                Row(
                  children: [
                    Expanded(
                      child: Image.asset(
                        AppImages.easypaisa,
                        height: 45.sp,
                        width: 105.sp,
                      ),
                    ),
                    SizedBox(width: 8.sp),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Color(0xffFFDFDB),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        alignment: Alignment.center,
                        child: Image.asset(
                          AppImages.jazzcash,
                          height: 45.sp,
                          width: 105.sp,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.sp),
                    Expanded(
                      child: Image.asset(
                        AppImages.card,
                        height: 45.sp,
                        width: 105.sp,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14.sp),
                Row(
                  children: [
                    Text(
                      'PKR 1,000',
                      style: AppTextStyles.title1.copyWith(
                        fontSize: 26.sp,
                        color: AppColors.blackColor,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.sp,
                        vertical: 4.sp,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        'No extra fees',
                        style: AppTextStyles.bodyMedium15.copyWith(
                          fontSize: 11.sp,
                          color: AppColors.greenColor,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 11.sp),
                SizedBox(
                  width: double.infinity,
                  height: 50.sp,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PaymentFailedScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.greenColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Open Payment Page',
                          style: AppTextStyles.bodyMedium15.copyWith(
                            color: AppColors.whiteColor,
                          ),
                        ),
                        SizedBox(width: 8.sp),
                        Image.asset(
                          AppImages.openPayment,
                          width: 18.sp,
                          height: 18.sp,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 5.sp),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      AppImages.paymentLock,
                      width: 11.sp,
                      height: 11.sp,
                    ),
                    SizedBox(width: 4.sp),
                    Text(
                      'Opens in your browser · SSL encrypted',
                      style: AppTextStyles.profileSubtitle.copyWith(
                        fontSize: 11.sp,
                        color: AppColors.blackColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class InAppPaymentCard extends StatelessWidget {
  const InAppPaymentCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 13.sp),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderOutlineColor, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Pay In-App',
                style: AppTextStyles.profileTitle.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.blackColor,
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 4.sp),
                decoration: BoxDecoration(
                  color: AppColors.paymentBorderColor,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  Platform.isAndroid ? '+20% GOOGLE FEE' : '+20% APPLE FEE',
                  style: AppTextStyles.title9.copyWith(
                    fontSize: 10.sp,
                    color: AppColors.blackColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.sp),
          Text(
            Platform.isAndroid
                ? 'Google requires a 20% fee on all in-app purchases - this is added to your total'
                : 'Apple requires a 20% fee on all in-app purchases - this is added to your total',
            style: AppTextStyles.profileSubtitle.copyWith(fontSize: 12.sp),
          ),
          SizedBox(height: 13.sp),
          Container(
            padding: EdgeInsets.all(13.sp),
            decoration: BoxDecoration(
              color: AppColors.bgColor,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Base Price',
                      style: AppTextStyles.profileSubtitle.copyWith(
                        fontSize: 12.sp,
                        color: AppColors.blackColor,
                      ),
                    ),
                    Text(
                      'PKR 1,000',
                      style: AppTextStyles.profileSubtitle.copyWith(
                        fontSize: 12.sp,
                        color: AppColors.blackColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 7.sp),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      Platform.isAndroid
                          ? 'Google service fee (20%)'
                          : 'Apple service fee (20%)',
                      style: AppTextStyles.profileSubtitle.copyWith(
                        fontSize: 12.sp,
                        color: AppColors.blackColor,
                      ),
                    ),
                    Text(
                      '+ PKR 200',
                      style: AppTextStyles.profileSubtitle.copyWith(
                        fontSize: 12.sp,
                        color: AppColors.blackColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.sp),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total',
                      style: AppTextStyles.title8.copyWith(
                        fontSize: 13.sp,
                        color: AppColors.blackColor,
                      ),
                    ),
                    Text(
                      'PKR 1,200',
                      style: AppTextStyles.title8.copyWith(
                        fontSize: 13.sp,
                        color: AppColors.blackColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 10.sp),
          SizedBox(
            width: double.infinity,
            height: 50.sp,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PaymentSuccessScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Platform.isAndroid
                    ? AppColors.whiteColor
                    : AppColors.blackColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  side: Platform.isAndroid
                      ? const BorderSide(color: Colors.black, width: 1)
                      : BorderSide.none,
                ),
                elevation: 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Platform.isAndroid
                      ? Image.asset(
                          AppImages.googleIcon,
                          width: 20.sp,
                          height: 20.sp,
                        )
                      : Icon(Icons.apple, color: Colors.white, size: 20.sp),
                  SizedBox(width: 8.sp),
                  Text(
                    'Pay PKR 658', // As seen in screenshot
                    style: AppTextStyles.bodyMedium15.copyWith(
                      color: Platform.isAndroid
                          ? Colors.black
                          : AppColors.whiteColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 5.sp),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(AppImages.paymentLock, width: 18.sp, height: 18.sp),
              SizedBox(width: 4.sp),
              Text(
                Platform.isAndroid
                    ? 'Processed securely by Google Play'
                    : 'Processed securely by Apple',
                style: AppTextStyles.profileSubtitle.copyWith(
                  fontSize: 11.sp,
                  color: AppColors.subtitleTextColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
