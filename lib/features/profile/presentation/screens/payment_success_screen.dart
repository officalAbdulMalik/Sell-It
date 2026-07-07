import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/routes/routes_name.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Decorative Success Icon
                    SizedBox(
                      width: 100.w,
                      height: 100.w,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Light green halo
                          Container(
                            width: 80.w,
                            height: 80.w,
                            decoration: BoxDecoration(
                              color: const Color(0xFF22C55E).withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                          ),
                          // Dark green circle
                          Container(
                            width: 56.w,
                            height: 56.w,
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
                            top: 10.w,
                            left: 15.w,
                            child: _buildDot(const Color(0xFFF97316), 6.w),
                          ),
                          Positioned(
                            top: 20.w,
                            right: 15.w,
                            child: _buildDot(const Color(0xFF3B82F6), 5.w),
                          ),
                          Positioned(
                            bottom: 25.w,
                            left: 10.w,
                            child: _buildDot(const Color(0xFFA855F7), 5.w),
                          ),
                          Positioned(
                            bottom: 10.w,
                            right: 20.w,
                            child: _buildDot(const Color(0xFFF59E0B), 7.w),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'Ad limit increased!',
                      style: AppTextStyles.profileTitle.copyWith(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Your payment was successful and 10 ads have been added to your account.',
                      style: AppTextStyles.profileSubtitle.copyWith(
                        fontSize: 14.sp,
                        color: AppColors.subtitleTextColor,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              ButtonComponent(
                text: 'Create Ad',
                backgroundColor: AppColors.stepperTextColor,
                textColor: Colors.white,
                showIconLeft: false,
                showIcon: false,
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(context, RoutesName.home, (route) => false);
                },
              ),
              SizedBox(height: 12.h),
              ButtonComponent(
                text: 'Home',
                backgroundColor: const Color(0xFFDBEAFE),
                textColor: AppColors.stepperTextColor,
                showIconLeft: false,
                showIcon: false,
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(context, RoutesName.home, (route) => false);
                },
              ),
              SizedBox(height: 24.h),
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
