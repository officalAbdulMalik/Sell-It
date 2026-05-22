import 'package:cell_it/configs/color/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppTextStyles {
  // fontSize: 30.sp, fontWeight: FontWeight.w700
  static TextStyle get title => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 30.sp,
    fontWeight: FontWeight.w700,
    color: AppColors.titleTextColor,
  );
  static TextStyle get title1 => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 24.sp,
    fontWeight: FontWeight.w700,
    color: AppColors.whiteColor,
  );
  static TextStyle get title2 => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 16.sp,
    fontWeight: FontWeight.w700,
    color: AppColors.titleTextColor,
  );
  static TextStyle get title3 => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 12.sp,
    fontWeight: FontWeight.w700,
    color: AppColors.primaryColor,
  );

  // fontSize: 16.sp, fontWeight: FontWeight.w500
  static TextStyle get description => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 16.sp,
    fontWeight: FontWeight.w500,
    color: AppColors.subtitleTextColor,
  );
  static TextStyle get descriptions => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 12.sp,
    fontWeight: FontWeight.w500,
    color: AppColors.subtitleTextColor,
  );

  // fontSize: 15.sp, fontWeight: FontWeight.w500
  static TextStyle get description1 => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 15.sp,
    fontWeight: FontWeight.w500,
    color: AppColors.TextFieldHintColor,
  );

  // fontSize: 14.sp, fontWeight: FontWeight.w600
  static TextStyle get labelText => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 14.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.labelTextColor,
  );

  // fontSize: 14.sp, fontWeight: FontWeight.w600
  static TextStyle get buttonText => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 14.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.titleTextColor,
  );
  static TextStyle get labelText1 => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 18.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.titleTextColor,
  );

  // fontSize: 14.sp, fontWeight: FontWeight.w500
  static TextStyle get buttonText1 => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
    color: AppColors.subtitleTextColor,
  );

  // fontSize: 14.sp, fontWeight: FontWeight.w700
  static TextStyle get buttonText2 => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 14.sp,
    fontWeight: FontWeight.w700,
    color: AppColors.primaryColor,
  );

  // fontSize: 14.sp, fontWeight: FontWeight.w700
  static TextStyle get cardText => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 11.sp,
    fontWeight: FontWeight.w400,
    color: AppColors.cardLightTextColor,
  );
}
