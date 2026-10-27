import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class AuthBackAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AuthBackAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      leadingWidth: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 16.sp,
      title: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              AppImages.arrowleft,
              matchTextDirection: true,
              height: 24.sp,
              width: 24.sp,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 10.sp),
            Text(
              context.l10n.backToLogin,
              style: AppTextStyles.buttonText1.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 12.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
