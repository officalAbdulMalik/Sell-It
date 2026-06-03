import 'package:cell_it/configs/color/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OtpBox extends StatelessWidget {
  final TextEditingController controller;

  const OtpBox({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48.w,
      height: 63.h,
      child: TextField(
        textAlign: TextAlign.center,
        textAlignVertical: TextAlignVertical.center,
        keyboardType: TextInputType.number,
        controller: controller,
        maxLength: 1,
        style: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 16.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.titleTextColor,
        ),
        decoration: InputDecoration(
          counterText: '',
          fillColor: AppColors.whiteColor,
          hintText: '○',
          errorStyle: const TextStyle(fontSize: 0, height: 0),
          hintStyle: TextStyle(
            fontSize: 10.sp,
            color: AppColors.TextFieldHintColor,
          ),
          filled: true,
          contentPadding: EdgeInsets.zero,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: const BorderSide(color: Color(0xFFE6E6E6)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: const BorderSide(color: Color(0xFFE6E6E6)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: BorderSide(
              color: AppColors.stepperTextColor,
              width: 1.5,
            ),
          ),
        ),
        onChanged: (value) {
          if (value.length == 1) {
            FocusScope.of(context).nextFocus();
          }
        },
      ),
    );
  }
}
