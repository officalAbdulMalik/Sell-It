import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/localization/app_locale.dart';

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
    final isTablet = Responsive.isTablet(context);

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
              borderRadius: BorderRadius.circular(isTablet ? 16.r : 16.r),
              border: Border.all(
                color: isSelected
                    ? data.borderColor
                    : AppColors.borderOutlineColor,
                width: isSelected ? 2 : 1, // 1px unselected, 2px selected
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(isTablet ? 16.sp : 12.sp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Icon ──────────────────────────────────────────────────
                  Container(
                    width: isTablet ? 42.sp : 40.sp,
                    height: isTablet ? 42.sp : 40.sp,
                    decoration: BoxDecoration(
                      color: data.imageContainerColor,
                      borderRadius: BorderRadius.circular(
                        isTablet ? 10.r : 8.r,
                      ),
                    ),
                    child: Center(
                      child: Image.asset(
                        data.imagePath,
                        width: isTablet ? 22.sp : 20.sp,
                        height: isTablet ? 22.sp : 20.sp,
                      ),
                    ),
                  ),
                  SizedBox(height: isTablet ? 10.sp : 12.sp),

                  // ── Title & Subtitle ──────────────────────────────────────
                  Text(
                    data.title,
                    style: AppTextStyles.title9.copyWith(
                      color: AppColors.blackColor,
                      fontWeight: FontWeight.w700,
                      fontSize: isTablet ? 16.sp : 14.sp,
                    ),
                  ),
                  SizedBox(height: 2.sp),
                  Text(
                    data.subtitle,
                    style: AppTextStyles.bodyMedium19.copyWith(
                      fontSize: isTablet ? 12.sp : 10.sp,
                      color: AppColors.cardLightTextColor,
                    ),
                  ),
                  SizedBox(height: isTablet ? 8.sp : 12.sp),

                  // ── Price ─────────────────────────────────────────────────
                  Text(
                    data.price,
                    style: AppTextStyles.bodyMedium15.copyWith(
                      fontSize: isTablet ? 22.sp : 18.sp,
                      color: AppColors.blackColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: isTablet ? 10.sp : 12.sp),

                  // ── Feature bullets ───────────────────────────────────────
                  ...data.features.map(
                    (f) => Padding(
                      padding: EdgeInsets.only(bottom: isTablet ? 6.sp : 6.sp),
                      child: _FeatureBullet(
                        label: f,
                        bulletColor: data.borderColor,
                      ),
                    ),
                  ),
                  const Spacer(),

                  // ── Boost button ──────────────────────────────────────────
                  _BoostButton(
                    label: context.l10n.boostFor(data.price),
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

          // ── "MOST POPULAR" badge ───────────────────────────────────────────
          if (data.isMostPopular)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 12.sp : 10.sp,
                  vertical: isTablet ? 5.sp : 4.sp,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(isTablet ? 16.r : 16.r),
                    bottomLeft: Radius.circular(isTablet ? 16.r : 16.r),
                  ),
                ),
                child: Text(
                  context.l10n.mostPopular,
                  style: AppTextStyles.bodyMedium15.copyWith(
                    fontSize: isTablet ? 10.sp : 10.sp,
                    fontWeight: FontWeight.w700,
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
    final isTablet = Responsive.isTablet(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          Icons.check_circle,
          color: bulletColor,
          size: isTablet ? 15.sp : 11.sp,
        ),
        SizedBox(width: isTablet ? 6.sp : 6.sp),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.bodyMedium19.copyWith(
              color: AppColors.blackColor,
              fontSize: isTablet ? 12.sp : null,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
/// Bottom boost button.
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
    final isTablet = Responsive.isTablet(context);
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: double.infinity,
        height: isTablet ? 44.sp : 47.sp,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(isTablet ? 10.r : 8.r),
          ),
          child: Center(
            child: Text(
              label,
              style: AppTextStyles.buttonText5.copyWith(
                fontSize: isTablet ? 14.sp : 15.sp,
                fontWeight: FontWeight.w700,
                color: isOutlined ? outlineColor : textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
