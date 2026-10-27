import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 117.sp,
          child: Divider(color: AppColors.TextFieldHintColor, thickness: 1),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.sp),
          child: Text(context.l10n.orDivider, style: AppTextStyles.buttonText3),
        ),
        SizedBox(
          width: 117.sp,
          child: Divider(color: AppColors.TextFieldHintColor, thickness: 1),
        ),
      ],
    );
  }
}
