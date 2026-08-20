import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/components/three_dot_loading.dart';

class ButtonComponent extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? iconcolor;
  final double? width;
  final double? height;
  final Color? textColor;
  final double? fontSize;
  final FontWeight? fontWeight;
  final bool showIcon;
  final bool isLoading;
  final IconData? icon;
  final double? borderRadius;
  final bool showIconLeft;
  final EdgeInsetsGeometry? padding;
  final String? iconPath;

  const ButtonComponent({
    super.key,
    this.textColor,
    required this.text,
    this.onPressed,
    this.backgroundColor,
    this.borderColor,
    this.iconcolor,
    this.width,
    this.height,
    this.showIconLeft = true,
    this.fontSize,
    this.fontWeight,
    this.showIcon = true,
    this.isLoading = false,
    this.icon,
    this.borderRadius,
    this.padding,
    this.iconPath,
  });

  @override
  Widget build(BuildContext context) {
    final defaultBgColor = backgroundColor ?? AppColors.stepperTextColor;
    final defaultFgColor = iconcolor ?? AppColors.whiteColor;

    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? 46.sp,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: defaultBgColor,
          foregroundColor: defaultFgColor,
          disabledBackgroundColor: defaultBgColor.withValues(alpha: 0.6),
          disabledForegroundColor: defaultFgColor.withValues(alpha: 0.6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius ?? 8.r),
            side: BorderSide(color: borderColor ?? Colors.transparent),
          ),
          elevation: 0,
        ),
        child: isLoading
            ? ThreeDotLoading(color: defaultFgColor, size: 8.r)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (showIconLeft) ...[
                    Image.asset(
                      iconPath ?? AppImages.logoutIcon,
                      width: 14.sp,
                      height: 14.sp,
                      color: defaultFgColor,
                    ),
                    SizedBox(width: 8.sp),
                  ],
                  Text(
                    text,
                    style: AppTextStyles.buttonText2.copyWith(
                      fontSize: fontSize ?? 15.sp,
                      fontWeight: fontWeight ?? FontWeight.w600,
                      color: textColor ?? AppColors.whiteColor,
                    ),
                  ),
                  if (showIcon) ...[
                    SizedBox(width: 8.sp),
                    Icon(icon ?? Icons.arrow_forward, size: 20.sp),
                  ],
                ],
              ),
      ),
    );
  }
}
