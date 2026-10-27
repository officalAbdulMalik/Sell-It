import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/custom_app_bar.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/profile/presentation/widgets/payment_screen_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: CustomAppBar(title: context.l10n.payment),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 19.sp),
              // Order Info Card
              Container(
                padding: EdgeInsets.only(
                  left: 16.sp,
                  right: 16.sp,
                  top: 22.sp,
                  bottom: 22.sp,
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
                      height: 45.sp,
                      width: 45.sp,
                      //  padding: EdgeInsets.all(12.sp),
                      decoration: BoxDecoration(
                        color: AppColors.containercolor,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Image.asset(
                        AppImages.increaseLimit,
                        height: 22.sp,
                        width: 22.sp,
                      ),
                    ),
                    SizedBox(width: 19.sp),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.standardBoost,
                            style: AppTextStyles.title8.copyWith(
                              fontSize: 13.sp,
                            ),
                          ),
                          SizedBox(height: 4.sp),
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
              SizedBox(height: 10.sp),

              Text(
                context.l10n.choosePaymentMethod,
                style: AppTextStyles.title8.copyWith(
                  fontSize: 12.sp,
                  color: AppColors.blackColor,
                ),
              ),
              SizedBox(height: 10.sp),

              // Web Payment Card
              const WebPaymentCard(),
              SizedBox(height: 10.sp),

              // OR Divider
              Row(
                children: [
                  const Expanded(
                    child: Divider(color: AppColors.profileSubtitleColor),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.sp),
                    child: Text(
                      context.l10n.orDivider,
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
              SizedBox(height: 10.sp),

              // In-App Payment Card
              const InAppPaymentCard(),
              SizedBox(height: 32.sp),
            ],
          ),
        ),
      ),
    );
  }
}
