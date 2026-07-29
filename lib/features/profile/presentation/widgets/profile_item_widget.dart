import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProfileItemWidget extends StatelessWidget {
  final String iconPath;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showBottomBorder;
  final double? iconSize;

  const ProfileItemWidget({
    super.key,
    required this.iconPath,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
    this.showBottomBorder = true,
    this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
        decoration: BoxDecoration(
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
              height: 24.h,
              width: 24.w,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.bgColor,
                shape: BoxShape.circle, // Makes the container circular
              ),
              child: Image.asset(iconPath, width: iconSize ?? 16.w, height: iconSize ?? 16.w),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.profileTitle),
                  SizedBox(height: 2.h),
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
