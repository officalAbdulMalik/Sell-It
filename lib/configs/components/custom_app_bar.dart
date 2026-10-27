import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cell_it/core/utils/responsive.dart';

/// A reusable app bar that implements [PreferredSizeWidget] so it can be
/// passed directly to [Scaffold.appBar].
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final VoidCallback? onBackPressed;
  final TextStyle? titleStyle;

  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.onBackPressed,
    this.titleStyle,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    return AppBar(
      backgroundColor: AppColors.whiteColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      toolbarHeight: isTablet ? 56.sp : kToolbarHeight,
      leading: GestureDetector(
        onTap: onBackPressed ?? () => Navigator.pop(context),
        child: Container(
          alignment: Alignment.center,
          padding: EdgeInsets.only(left: isTablet ? 12.sp : 16.sp),
          child: Image.asset(
            AppImages.arrowleft,
            matchTextDirection: true,
            width: isTablet ? 24.sp : 24.sp,
            height: isTablet ? 24.sp : 24.sp,
          ),
        ),
      ),
      title: Text(
        title,
        style:
            titleStyle ??
            AppTextStyles.headerText.copyWith(
              fontSize: isTablet ? 16.sp : 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.blackTextColor,
            ),
      ),
      actions: actions,
    );
  }

  /// Must be declared so Scaffold knows the height of this app bar.
  @override
  Size get preferredSize => const Size.fromHeight(56);
}
