import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/features/profile/presentation/screens/payment_success_screen.dart';
import 'package:cell_it/features/profile/presentation/widgets/increase_ad_limit/ad_usage_card.dart';
import 'package:cell_it/features/profile/presentation/widgets/increase_ad_limit/extra_ad_pack_card.dart';
import 'package:cell_it/features/profile/presentation/widgets/increase_ad_limit/discount_banner.dart';
import 'package:cell_it/features/profile/presentation/widgets/increase_ad_limit/why_upgrade_section.dart';
import 'package:cell_it/features/profile/presentation/widgets/increase_ad_limit/about_ad_limits_box.dart';
import 'package:cell_it/features/profile/presentation/widgets/increase_ad_limit/checklist_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class IncreaseAdLimitScreen extends StatelessWidget {
  const IncreaseAdLimitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: AppBar(
        backgroundColor: AppColors.whiteColor,
        elevation: 0,
        leading: IconButton(
          icon: Image.asset(AppImages.arrowleft, width: 24.w, height: 24.w),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Increase Ad Limit',
          style: AppTextStyles.profileTitle.copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.titleTextColor,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AdUsageCard(),
              SizedBox(height: 10.h),
              const ExtraAdPackCard(),
              SizedBox(height: 10.h),
              const DiscountBanner(),
              SizedBox(height: 10.h),
              const WhyUpgradeSection(),
              SizedBox(height: 24.h),
              const AboutAdLimitsBox(),
              SizedBox(height: 24.h),
              const ChecklistSection(),
              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              offset: const Offset(0, -4),
              blurRadius: 10,
            ),
          ],
        ),
        child: SafeArea(
          child: ButtonComponent(
            text: 'Buy 10 More Ads - Rs 1000',
            backgroundColor: AppColors.stepperTextColor,
            textColor: Colors.white,
            showIconLeft: false,
            showIcon: false,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PaymentSuccessScreen(),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
