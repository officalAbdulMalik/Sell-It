import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// ─────────────────────────────────────────────────────────────────────────────
/// Data model for a promote package.
// ─────────────────────────────────────────────────────────────────────────────
class PromotePackageData {
  final String title;
  final String subtitle; // e.g. "3 days · ~2,000 users"
  final String price; // e.g. "Rs 299"
  final List<String> features;
  final String imagePath;
  final Color imageContainerColor;
  final Color buttonColor; // light bg (used for outlined) OR solid (filled)
  final Color
  buttonTextColor; // text/border color for outlined; white for filled
  final Color borderColor; // card selection border + bullet color
  final bool isMostPopular;
  final bool isOutlinedButton;

  const PromotePackageData({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.features,
    required this.imagePath,
    required this.imageContainerColor,
    required this.buttonColor,
    required this.buttonTextColor,
    required this.borderColor,
    this.isMostPopular = false,
    this.isOutlinedButton = false,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
/// Full package card with optional "MOST POPULAR" badge (Stack overlay so it
/// doesn't push content down), feature bullets, and a boost button.
// ─────────────────────────────────────────────────────────────────────────────
class PromotePackageCard extends StatelessWidget {
  final PromotePackageData data;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onBoostTap;

  const PromotePackageCard({
    super.key,
    required this.data,
    required this.isSelected,
    required this.onTap,
    this.onBoostTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // ── Card container ─────────────────────────────────────────────────
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: isSelected
                    ? data.borderColor
                    : AppColors.borderOutlineColor,
                width: isSelected ? 2 : 1, // 1px unselected, 2px selected
              ),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(14.w, 14.h, 12.w, 12.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Leave space at top for the badge when most popular
                  if (data.isMostPopular) SizedBox(height: 8.h),

                  // ── Icon ──────────────────────────────────────────────────
                  Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: data.imageContainerColor,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Center(
                      child: Image.asset(
                        data.imagePath,
                        width: 20.w,
                        height: 20.w,
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),

                  // ── Title & Subtitle ──────────────────────────────────────
                  Text(
                    data.title,
                    style: AppTextStyles.title9.copyWith(
                      color: AppColors.blackColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 14.sp,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    data.subtitle,
                    style: AppTextStyles.bodyMedium19.copyWith(
                      fontSize: 10.sp,
                      color: AppColors
                          .cardLightTextColor, // A grey color is better here
                    ),
                  ),
                  SizedBox(height: 12.h),

                  // ── Price ─────────────────────────────────────────────────
                  Text(
                    data.price,
                    style: AppTextStyles.bodyMedium15.copyWith(
                      fontSize: 18.sp,
                      color: AppColors.blackColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12.h),

                  // ── Feature bullets ───────────────────────────────────────
                  ...data.features.map(
                    (f) => Padding(
                      padding: EdgeInsets.only(bottom: 6.h),
                      child: _FeatureBullet(
                        label: f,
                        bulletColor: data.borderColor,
                      ),
                    ),
                  ),
                  const Spacer(),

                  // ── Boost button ──────────────────────────────────────────
                  _BoostButton(
                    label: 'Boost for ${data.price}',
                    backgroundColor: data.buttonColor,
                    textColor: data.buttonTextColor,
                    isOutlined: data.isOutlinedButton,
                    outlineColor: data.borderColor,
                    onTap: onBoostTap,
                  ),
                ],
              ),
            ),
          ),

          // ── "MOST POPULAR" badge — overlaid at top-right, zero layout cost ─
          if (data.isMostPopular)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(16.r),
                    bottomLeft: Radius.circular(16.r),
                  ),
                ),
                child: Text(
                  'MOST POPULAR',
                  style: AppTextStyles.bodyMedium15.copyWith(
                    fontSize: 10.sp,

                    color: AppColors.whiteColor,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
/// A single feature bullet row: coloured check icon + label.
// ─────────────────────────────────────────────────────────────────────────────
class _FeatureBullet extends StatelessWidget {
  final String label;
  final Color bulletColor;

  const _FeatureBullet({required this.label, required this.bulletColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(Icons.check_circle, color: bulletColor, size: 11.sp),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.bodyMedium19.copyWith(
              color: AppColors.blackColor,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
/// Bottom boost button.
/// • Outlined  → light `backgroundColor` + colored `outlineColor` border + colored text
/// • Filled    → solid `backgroundColor` + white text
// ─────────────────────────────────────────────────────────────────────────────
class _BoostButton extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final bool isOutlined;
  final Color outlineColor;
  final VoidCallback? onTap;

  const _BoostButton({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    required this.isOutlined,
    required this.outlineColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: double.infinity,
        height: 47.h,
        child: DecoratedBox(
          decoration: BoxDecoration(
            // Always use backgroundColor (light tint for outlined, solid for filled)
            color: backgroundColor,
            borderRadius: BorderRadius.circular(8.r),
            // border: isOutlined
            //     ? Border.all(color: outlineColor, width: 1.5)
            //     : null,
          ),
          child: Center(
            child: Text(
              label,
              style: AppTextStyles.buttonText5.copyWith(
                fontSize: 15.sp,

                // Outlined → use outlineColor for text; Filled → use textColor
                color: isOutlined ? outlineColor : textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
