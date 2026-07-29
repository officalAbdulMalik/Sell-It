import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
    return AppBar(
      backgroundColor: AppColors.whiteColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      leading: GestureDetector(
        onTap: onBackPressed ?? () => Navigator.pop(context),
        child: Padding(
          padding: EdgeInsets.only(left: 32.w),
          child: Image.asset(AppImages.arrowleft, width: 24.w, height: 24.h),
        ),
      ),
      title: Text(
        title,
        style:
            titleStyle ??
            AppTextStyles.headerText.copyWith(
              fontSize: 15.sp,
              color: AppColors.blackTextColor,
            ),
      ),
      actions: actions,
    );
  }

  /// Must be declared so Scaffold knows the height of this app bar.
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
