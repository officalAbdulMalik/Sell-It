import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomSearchTextField extends StatelessWidget {
  final String imagePath;
  final Color fillColor;
  final TextEditingController searchController;
  final String hintText;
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
    this.hintText = 'Search for products',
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
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return Container(
      height: height,
      width: double.infinity,
      decoration: hasShadow
          ? BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(8.r),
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
        style: AppTextStyles.title4.copyWith(fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: fillColor,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: isLandscape ? 4.h : 8.h,
          ),
          hintText: hintText,
          hintStyle: hintStyle ?? AppTextStyles.description1,
          prefixIcon: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Image.asset(
              imagePath,
              height: 16.h,
              width: 16.w,
              fit: BoxFit.contain,
              color: AppColors.subtitleTextColor,
            ),
          ),
          prefixIconConstraints: BoxConstraints(
            minWidth: isLandscape ? 32.w : 40.w,
            minHeight: isLandscape ? 32.h : 40.h,
          ),
          suffixIcon: suffixIcon,
        ),
      ),
    );
  }
}
