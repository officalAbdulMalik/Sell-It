import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// White card with a titled header, used for every block on the pipeline test
/// screen so the four outputs read as one consistent list.
class MediaTestSection extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? trailing;
  final EdgeInsetsGeometry? contentPadding;

  const MediaTestSection({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 16.sp),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderOutlineColor),
      ),
      padding: contentPadding ?? EdgeInsets.all(16.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.title2),
                    if (subtitle != null) ...[
                      SizedBox(height: 2.sp),
                      Text(subtitle!, style: AppTextStyles.descriptions),
                    ],
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          SizedBox(height: 12.sp),
          child,
        ],
      ),
    );
  }
}

/// Small pill used for badges such as `x264 CRF 24` or `lossless copy`.
class MediaTestBadge extends StatelessWidget {
  final String label;
  final Color? background;
  final Color? foreground;

  const MediaTestBadge({
    super.key,
    required this.label,
    this.background,
    this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 4.sp),
      decoration: BoxDecoration(
        color: background ?? AppColors.colorWith10Opacity,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        style: AppTextStyles.cardText2.copyWith(
          color: foreground ?? AppColors.stepperTextColor,
        ),
      ),
    );
  }
}

/// One `label — value` line inside a stats block.
class MediaTestStatRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const MediaTestStatRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.sp),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108.sp,
            child: Text(label, style: AppTextStyles.descriptions),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.descriptions2.copyWith(
                color: valueColor ?? AppColors.blackTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
