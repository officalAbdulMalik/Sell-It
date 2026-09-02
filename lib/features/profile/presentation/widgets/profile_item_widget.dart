import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProfileItemWidget extends StatelessWidget {
  final String? iconPath;
  final IconData? iconData;
  final Widget? customIcon;
  final Color? iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showBottomBorder;
  final double? iconSize;
  final bool isSelected;

  const ProfileItemWidget({
    super.key,
    this.iconPath,
    this.iconData,
    this.customIcon,
    this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
    this.showBottomBorder = true,
    this.iconSize,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.sp, horizontal: 16.sp),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEFF4FF) : Colors.transparent,
          border: Border(
            bottom: showBottomBorder
                ? const BorderSide(
                    color: AppColors.borderOutlineColor,
                    width: 1,
                  )
                : BorderSide.none,
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 24.sp,
              width: 24.sp,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.bgColor,
                shape: BoxShape.circle, // Makes the container circular
              ),
              child: customIcon ??
                  (iconData != null
                      ? Icon(
                          iconData,
                          size: iconSize ?? 15.sp,
                          color: iconColor ?? AppColors.stepperTextColor,
                        )
                      : (iconPath != null
                          ? Image.asset(
                              iconPath!,
                              width: iconSize ?? 16.sp,
                              height: iconSize ?? 16.sp,
                            )
                          : const SizedBox.shrink())),
            ),
            SizedBox(width: 10.sp),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.profileTitle),
                  SizedBox(height: 2.sp),
                  Text(subtitle, style: AppTextStyles.profileSubtitle),
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else
              const Icon(
                Icons.chevron_right,
                color: AppColors.blackTextColor,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
