import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AuthErrorContainer extends StatelessWidget {
  final String? errorMessage;
  const AuthErrorContainer({super.key, this.errorMessage});

  @override
  Widget build(BuildContext context) {
    if (errorMessage == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      margin: const EdgeInsets.only(bottom: 24.0),
      decoration: BoxDecoration(
        color: AppColors.errorBgColor,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: AppColors.errorborderColor),
      ),
      child: Row(
        children: [
          Image.asset(AppImages.authinfo, height: 16.sp, width: 16.sp),
          const SizedBox(width: 8.0),
          Expanded(
            child: Text(
              errorMessage!,
              style: AppTextStyles.descriptions.copyWith(
                fontSize: 14.sp,
                color: AppColors.errorTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
