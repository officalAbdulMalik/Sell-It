import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class ChatPlaceholder extends StatelessWidget {
  const ChatPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              AppImages.chatIcon,
              height: 60.sp,
              width: 60.sp,
              color: AppColors.primaryColor,
            ),
            SizedBox(height: 16.sp),
            Text(
              context.l10n.selectChatToView,
              textAlign: TextAlign.center,
              style: AppTextStyles.title2.copyWith(color: AppColors.dotsColor),
            ),
          ],
        ),
      ),
    );
  }
}
