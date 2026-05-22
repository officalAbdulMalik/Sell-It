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

  const CustomSearchTextField({
    required this.imagePath,
    this.fillColor = AppColors.whiteColor,
    required this.searchController,
    this.hintText = 'Search for products',
    super.key,
    this.hintStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A09101D),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: TextFormField(
        controller: searchController,
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.r),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: fillColor,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 12.h,
          ),
          hintText: hintText,
          hintStyle: hintStyle ?? AppTextStyles.description1,
          prefixIcon: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Image.asset(
              imagePath,
              height: 12.h,
              width: 12.w,
              fit: BoxFit.contain,
            ),
          ),
          prefixIconConstraints: BoxConstraints(
            minWidth: 40.w,
            minHeight: 40.w,
          ),
        ),
      ),
    );
  }
}
