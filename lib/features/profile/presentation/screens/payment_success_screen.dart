import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/routes/routes_name.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.sp),
          child: Column(
            children: [
              const Spacer(),
              // Decorative Success Icon
              SizedBox(
                width: 100.sp,
                height: 100.sp,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Light green halo
                    Container(
                      width: 80.sp,
                      height: 80.sp,
                      decoration: BoxDecoration(
                        color: const Color(0xFF22C55E).withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                    ),
                    // Dark green circle
                    Container(
                      width: 56.sp,
                      height: 56.sp,
                      decoration: const BoxDecoration(
                        color: Color(0xFF22C55E),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 32.sp,
                      ),
                    ),
                    // Decorative dots
                    Positioned(
                      top: 10.sp,
                      left: 15.sp,
                      child: _buildDot(const Color(0xFFF97316), 6.sp),
                    ),
                    Positioned(
                      top: 20.sp,
                      right: 15.sp,
                      child: _buildDot(const Color(0xFF3B82F6), 5.sp),
                    ),
                    Positioned(
                      bottom: 25.sp,
                      left: 10.sp,
                      child: _buildDot(const Color(0xFFA855F7), 5.sp),
                    ),
                    Positioned(
                      bottom: 10.sp,
                      right: 20.sp,
                      child: _buildDot(const Color(0xFFF59E0B), 7.sp),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.sp),
              Text(
                context.l10n.adLimitIncreased,
                style: AppTextStyles.profileTitle.copyWith(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.sp),
              Text(
                context.l10n.adLimitIncreasedBody,
                style: AppTextStyles.profileSubtitle.copyWith(
                  fontSize: 14.sp,
                  color: AppColors.subtitleTextColor,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 30.sp),
              ButtonComponent(
                text: context.l10n.createAd,
                backgroundColor: AppColors.stepperTextColor,
                textColor: Colors.white,
                showIconLeft: false,
                showIcon: false,
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    RoutesName.home,
                    (route) => false,
                  );
                },
              ),
              SizedBox(height: 12.sp),
              ButtonComponent(
                text: context.l10n.home,
                backgroundColor: const Color(0xFFDBEAFE),
                textColor: AppColors.stepperTextColor,
                showIconLeft: false,
                showIcon: false,
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    RoutesName.home,
                    (route) => false,
                  );
                },
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDot(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
