import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class CustomSearchTextField extends StatelessWidget {
  final String imagePath;
  final Color fillColor;
  final TextEditingController searchController;
  final String? hintText;
  final TextStyle? hintStyle;
  final double height;
  final double width;
  final bool readOnly;
  final bool hasShadow;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final bool autofocus;
  final Widget? suffixIcon;

  const CustomSearchTextField({
    required this.imagePath,
    this.fillColor = AppColors.whiteColor,
    required this.searchController,
    this.hintText,
    super.key,
    this.hintStyle,
    this.readOnly = false,
    this.hasShadow = true,
    this.height = 47,
    this.width = double.infinity,
    this.onTap,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.autofocus = false,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    final effectiveHeight = isTablet ? 50.sp : height;
    final effectiveFontSize = isTablet ? 14.sp : null;
    final iconSize = isTablet ? 18.sp : 3.sp;

    return Container(
      height: effectiveHeight,
      width: double.infinity,
      decoration: hasShadow
          ? BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(isTablet ? 10.r : 8.r),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black5pacity,
                  blurRadius: 2,
                  spreadRadius: 0,
                  offset: const Offset(0, 1),
                ),
              ],
            )
          : null,
      child: TextFormField(
        controller: searchController,
        focusNode: focusNode,
        autofocus: autofocus,
        readOnly: readOnly,
        onTap: onTap,
        onChanged: onChanged,
        onFieldSubmitted: onSubmitted,
        textAlignVertical: TextAlignVertical.center,
        style: AppTextStyles.title4.copyWith(
          fontWeight: FontWeight.w500,
          fontSize: effectiveFontSize,
        ),
        decoration: InputDecoration(
          isDense: true,
          isCollapsed: false,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(isTablet ? 10.r : 8.r),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(isTablet ? 10.r : 8.r),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(isTablet ? 10.r : 8.r),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: fillColor,
          contentPadding: EdgeInsets.symmetric(
            horizontal: isTablet ? 16.sp : 16.sp,
            vertical: isTablet ? 12.sp : (isLandscape ? 4.sp : 8.sp),
          ),
          hintText: hintText ?? context.l10n.searchForProducts,
          hintStyle: (hintStyle ?? AppTextStyles.description1).copyWith(
            fontSize: effectiveFontSize,
          ),
          prefixIcon: Padding(
            padding: EdgeInsets.symmetric(horizontal: isTablet ? 12.sp : 14.sp),
            child: Image.asset(
              imagePath,
              height: iconSize,
              width: iconSize,
              fit: BoxFit.contain,
              color: AppColors.subtitleTextColor,
            ),
          ),
          // prefixIconConstraints: BoxConstraints(
          //   minWidth: isTablet ? 40.sp : (isLandscape ? 32.sp : 40.sp),
          //   minHeight: isTablet ? 40.sp : (isLandscape ? 32.sp : 40.sp),
          // ),
          suffixIcon: suffixIcon,
        ),
      ),
    );
  }
}
