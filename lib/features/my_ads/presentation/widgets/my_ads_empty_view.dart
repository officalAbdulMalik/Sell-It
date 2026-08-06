import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MyAdsEmptyView extends StatelessWidget {
  final String tab;
  const MyAdsEmptyView({super.key, required this.tab});

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!isTablet) ...[
              Container(
                height: 100.r,
                width: 100.r,
                decoration: const BoxDecoration(
                  color: Color(0xFFF4F5F7), // Light grey background
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    CupertinoIcons.search,
                    size: 40.sp,
                    color: AppColors.blackTextColor,
                  ),
                ),
              ),
              SizedBox(height: 16.h),
            ],
            Text(
              'No Ads Yet',
              style: AppTextStyles.title.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.blackTextColor,
              ),
            ),
            SizedBox(height: 8.h),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isTablet ? 100.w : 40.w,
              ),
              child: Text(
                'Start selling today! Post your first listing\nand reach thousands of buyers.',
                textAlign: TextAlign.center,
                style: AppTextStyles.descriptions.copyWith(
                  fontSize: 14.sp,
                  color: AppColors.cardLightTextColor,
                ),
              ),
            ),
            if (!isTablet) ...[
              SizedBox(height: 24.h),
              SizedBox(
                width: 250.w, // Match design button width
                child: ButtonComponent(
                  text: 'Start Selling',
                  onPressed: () {
                    AuthGate.check(context, () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CreateListingScreen(),
                        ),
                      );
                    });
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
