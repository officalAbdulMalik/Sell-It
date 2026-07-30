import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PaymentFailedScreen extends StatelessWidget {
  const PaymentFailedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Decorative Failed Icon
                        SizedBox(
                          width: 100.w,
                          height: 100.w,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Light red halo
                              Container(
                                width: 80.w,
                                height: 80.w,
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFFEF4444,
                                  ).withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              // Dark red circle
                              Container(
                                width: 56.w,
                                height: 56.w,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEF4444),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 32.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          'Payment failed',
                          style: AppTextStyles.profileTitle.copyWith(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'We couldn\'t process your payment. No charge was made — please try again or use a different method.',
                          style: AppTextStyles.profileSubtitle.copyWith(
                            fontSize: 14.sp,
                            color: AppColors.subtitleTextColor,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 16.h),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Error code',
                                style: AppTextStyles.profileSubtitle.copyWith(
                                  fontSize: 12.sp,
                                  color: AppColors.subtitleTextColor,
                                ),
                              ),
                              Text(
                                'PAY_DECLINED_402',
                                style: AppTextStyles.profileTitle.copyWith(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'Courier',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  ButtonComponent(
                    text: 'Retry Payment',
                    backgroundColor: AppColors.stepperTextColor,
                    textColor: Colors.white,
                    showIconLeft: false,
                    showIcon: false,
                    onPressed: () {
                      Navigator.pop(context); // Go back
                    },
                  ),
                  SizedBox(height: 12.h),
                  ButtonComponent(
                    text: 'Contact Support',
                    backgroundColor: const Color(0xFFDBEAFE),
                    textColor: AppColors.stepperTextColor,
                    showIconLeft: false,
                    showIcon: false,
                    onPressed: () {
                      Navigator.pop(context); // Go back
                    },
                  ),
                  SizedBox(height: 24.h),
                ],
              ),
            ),
            Positioned(
              left: 16.w,
              top: 16.w,
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Icon(
                  Icons.close,
                  color: AppColors.titleTextColor,
                  size: 24.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
