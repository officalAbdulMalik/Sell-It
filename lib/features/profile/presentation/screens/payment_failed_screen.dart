import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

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
              padding: EdgeInsets.symmetric(horizontal: 24.sp),
              child: Column(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Decorative Failed Icon
                        SizedBox(
                          width: 100.sp,
                          height: 100.sp,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Light red halo
                              Container(
                                width: 80.sp,
                                height: 80.sp,
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFFEF4444,
                                  ).withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              // Dark red circle
                              Container(
                                width: 56.sp,
                                height: 56.sp,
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
                        SizedBox(height: 16.sp),
                        Text(
                          context.l10n.paymentFailed,
                          style: AppTextStyles.profileTitle.copyWith(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8.sp),
                        Text(
                          context.l10n.paymentFailedBody,
                          style: AppTextStyles.profileSubtitle.copyWith(
                            fontSize: 14.sp,
                            color: AppColors.subtitleTextColor,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 16.sp),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.sp,
                            vertical: 12.sp,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                context.l10n.errorCode,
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
                    text: context.l10n.retryPayment,
                    backgroundColor: AppColors.stepperTextColor,
                    textColor: Colors.white,
                    showIconLeft: false,
                    showIcon: false,
                    onPressed: () {
                      Navigator.pop(context); // Go back
                    },
                  ),
                  SizedBox(height: 12.sp),
                  ButtonComponent(
                    text: context.l10n.contactSupport,
                    backgroundColor: const Color(0xFFDBEAFE),
                    textColor: AppColors.stepperTextColor,
                    showIconLeft: false,
                    showIcon: false,
                    onPressed: () {
                      Navigator.pop(context); // Go back
                    },
                  ),
                  SizedBox(height: 24.sp),
                ],
              ),
            ),
            Positioned(
              left: 16.sp,
              top: 16.sp,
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
