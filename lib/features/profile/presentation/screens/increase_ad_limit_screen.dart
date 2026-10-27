import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/custom_app_bar.dart';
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
import 'package:cell_it/core/localization/app_locale.dart';

class IncreaseAdLimitScreen extends StatelessWidget {
  const IncreaseAdLimitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: CustomAppBar(
        title: context.l10n.increaseAdLimit,
        titleStyle: AppTextStyles.headerTextstyle,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 14.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AdUsageCard(),
              SizedBox(height: 10.sp),
              const ExtraAdPackCard(),
              SizedBox(height: 10.sp),
              const DiscountBanner(),
              SizedBox(height: 10.sp),
              const WhyUpgradeSection(),
              SizedBox(height: 24.sp),
              const AboutAdLimitsBox(),
              SizedBox(height: 24.sp),
              const ChecklistSection(),
              SizedBox(height: 32.sp),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 16.sp),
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
            text: context.l10n.buyMoreAdsPrice,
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
