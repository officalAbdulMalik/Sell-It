import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class MyAdsSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool isLandscape;

  const MyAdsSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    this.isLandscape = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: isLandscape ? 44 : 44.sp,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppColors.blackColor.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: AppColors.titleTextColor.withValues(alpha: 0.04),
            spreadRadius: 0,
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: AppTextStyles.descriptions.copyWith(
          color: AppColors.titleTextColor,
          fontSize: isLandscape ? 12.sp : 14.sp,
        ),
        decoration: InputDecoration(
          hintText: context.l10n.searchAd,
          hintStyle: AppTextStyles.descriptions.copyWith(
            color: AppColors.TextFieldHintColor,
            fontSize: isLandscape ? 11.sp : 13.sp,
          ),
          prefixIcon: Padding(
            padding: EdgeInsets.all(isLandscape ? 10.0 : 12.0),
            child: Image.asset(
              AppImages.searchIcon,
              height: isLandscape ? 20 : 16.sp,
              width: isLandscape ? 20 : 16.sp,
            ),
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            vertical: isLandscape ? 8 : 12.sp,
            horizontal: 4.sp,
          ),
        ),
      ),
    );
  }
}
