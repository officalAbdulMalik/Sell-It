import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class MyAdsEmptyView extends StatelessWidget {
  final String tab;
  const MyAdsEmptyView({super.key, required this.tab});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              context.l10n.noAdsYet,
              style: AppTextStyles.title.copyWith(
                fontSize: 22.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.blackColor,
              ),
            ),
            SizedBox(height: 10.sp),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 40.sp),
              child: Text(
                context.l10n.startSellingToday,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium19.copyWith(
                  fontSize: 14.sp,
                  color: AppColors.blackColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
