import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class ActionConfirmationDialog extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onYes;
  final bool isDestructive;
  final bool isLoading;
  final bool popOnYes;

  const ActionConfirmationDialog({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onYes,
    this.isDestructive = false,
    this.isLoading = false,
    this.popOnYes = true,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 40.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      backgroundColor: AppColors.whiteColor,
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 26.sp, vertical: 28.sp),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isDestructive)
                Padding(
                  padding: EdgeInsets.only(bottom: 20.sp),
                  child: Image.asset(
                    AppImages.danger,
                    width: 120.sp,
                    height: 120.sp,
                    fit: BoxFit.contain,
                  ),
                ),
              Text(
                title,
                style: AppTextStyles.title.copyWith(
                  fontSize: 24.sp,
                  color: AppColors.deleteMessageTextColor,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.sp),
              Text(
                subtitle,
                style: AppTextStyles.descriptions.copyWith(
                  color: AppColors.deletecontentTextColor,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 15.sp),
              GestureDetector(
                onTap: isLoading
                    ? null
                    : () {
                        if (popOnYes) {
                          Navigator.pop(context);
                        }
                        onYes();
                      },
                child: Container(
                  height: 56.sp,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: isDestructive
                        ? AppColors.redColor1
                        : AppColors.stepperTextColor,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  alignment: Alignment.center,
                  child: isLoading
                      ? SizedBox(
                          height: 20.sp,
                          width: 20.sp,
                          child: const CircularProgressIndicator(
                            color: AppColors.whiteColor,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          context.l10n.yes,
                          style: AppTextStyles.buttonText.copyWith(
                            color: AppColors.whiteColor,
                            fontSize: 15.sp,
                          ),
                        ),
                ),
              ),
              SizedBox(height: 15.sp),
              GestureDetector(
                onTap: isLoading ? null : () => Navigator.pop(context),
                child: Container(
                  width: double.infinity,
                  height: 56.sp,
                  decoration: BoxDecoration(
                    color: isDestructive
                        ? AppColors.redColor1.withValues(alpha: 0.20)
                        : AppColors.colorWith10Opacity,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    context.l10n.noBtn,
                    style: AppTextStyles.buttonText.copyWith(
                      color: isDestructive
                          ? AppColors.redColor1
                          : AppColors.stepperTextColor,
                      fontSize: 15.sp,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
