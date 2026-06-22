import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomTextField extends StatefulWidget {
  final String? hintText;
  final TextEditingController? controller;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final bool readOnly;
  final VoidCallback? onTap;
  final Color? fillColor;
  final int? maxLines;

  const CustomTextField({
    super.key,
    this.hintText,
    this.controller,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.validator,
    this.onChanged,
    this.readOnly = false,
    this.onTap,
    this.fillColor = AppColors.whiteColor,
    this.maxLines = 1,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool _isObscured;

  @override
  void initState() {
    super.initState();
    _isObscured = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Build the suffix: if it's a password field, show the toggle eye icon;
    // otherwise fall back to whatever suffixIcon was passed in.
    Widget? effectiveSuffix;
    if (widget.obscureText) {
      effectiveSuffix = GestureDetector(
        onTap: () => setState(() => _isObscured = !_isObscured),
        child: Icon(
          _isObscured
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          size: 20.sp,
          color: colorScheme.onSurface.withOpacity(0.5),
        ),
      );
    } else {
      effectiveSuffix = widget.suffixIcon;
    }

    return Container(
      height: widget.maxLines == 1 ? 47.h : null,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white, // Bg/Card background
        borderRadius: BorderRadius.circular(8.r),

        border: Border.all(
          color: const Color(0xFFF3F4F6), // Border color
          width: 1,
        ),

        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            offset: Offset(0, 1), // X:0 Y:1
            blurRadius: 2,
            spreadRadius: 0,
          ),
        ],
      ),
      child: TextFormField(
        controller: widget.controller,
        obscureText: _isObscured,
        keyboardType: widget.keyboardType,
        validator: widget.validator,
        onChanged: widget.onChanged,
        maxLines: widget.maxLines,

        readOnly: widget.readOnly,
        onTap: widget.onTap,

        cursorColor: colorScheme.onSurface,
        style: AppTextStyles.labelText,

        decoration: InputDecoration(
          hintText: widget.hintText,
          errorStyle: const TextStyle(
            color: Colors.red,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          hintStyle: AppTextStyles.description1,
          filled: true,
          fillColor: widget.fillColor,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 12.h,
          ),
          prefixIcon: widget.prefixIcon != null
              ? Padding(
                  padding: EdgeInsets.only(left: 12.w, right: 8.w),
                  child: widget.prefixIcon,
                )
              : null,
          prefixIconConstraints: BoxConstraints(
            minWidth: 20.w,
            minHeight: 20.h,
          ),
          suffixIcon: effectiveSuffix != null
              ? Padding(
                  padding: EdgeInsets.only(right: 12.w, left: 8.w),
                  child: effectiveSuffix,
                )
              : null,
          suffixIconConstraints: BoxConstraints(
            minWidth: 20.w,
            minHeight: 20.h,
          ),
          border: InputBorder.none,
          // border: OutlineInputBorder(
          //   borderRadius: BorderRadius.circular(12.r),
          //   borderSide: BorderSide(color: colorScheme.onSecondary, width: 1),
          // ),
          // enabledBorder: OutlineInputBorder(
          //   borderRadius: BorderRadius.circular(12.r),
          //   borderSide: BorderSide(color: colorScheme.onSecondary, width: 1),
          // ),
          // focusedBorder: OutlineInputBorder(
          //   borderRadius: BorderRadius.circular(12.r),
          //   borderSide: BorderSide(color: colorScheme.onSecondary, width: 1),
          // ),
          // errorBorder: OutlineInputBorder(
          //   borderRadius: BorderRadius.circular(12.r),
          //   borderSide: BorderSide(color: Colors.red, width: 1),
          // ),
          // focusedErrorBorder: OutlineInputBorder(
          //   borderRadius: BorderRadius.circular(12.r),
          //   borderSide: BorderSide(color: colorScheme.error, width: 1),
          // ),
        ),
      ),
    );
  }
}
