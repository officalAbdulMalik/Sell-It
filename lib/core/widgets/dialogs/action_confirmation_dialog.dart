import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/core/utils/responsive.dart';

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
    final isTablet = Responsive.isTablet(context);

    return Dialog(
      insetPadding: isTablet
          ? EdgeInsets.symmetric(horizontal: MediaQuery.sizeOf(context).width * 0.25)
          : const EdgeInsets.symmetric(horizontal: 40.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      backgroundColor: AppColors.whiteColor,
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 26.w, vertical: 28.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isDestructive)
                Padding(
                  padding: EdgeInsets.only(bottom: 20.h),
                  child: Image.asset(
                    AppImages.danger,
                    width: 120.w,
                    height: 120.h,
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
              SizedBox(height: 8.h),
              Text(
                subtitle,
                style: AppTextStyles.descriptions.copyWith(
                  color: AppColors.deletecontentTextColor,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 15.h),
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
                  height: 56.h,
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
                          height: 20.h,
                          width: 20.h,
                          child: const CircularProgressIndicator(
                            color: AppColors.whiteColor,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          'Yes',
                          style: AppTextStyles.buttonText.copyWith(
                            color: AppColors.whiteColor,
                            fontSize: 15.sp,
                          ),
                        ),
                ),
              ),
              SizedBox(height: 15.h),
              GestureDetector(
                onTap: isLoading ? null : () => Navigator.pop(context),
                child: Container(
                  width: double.infinity,
                  height: 56.h,
                  decoration: BoxDecoration(
                    color: isDestructive
                        ? AppColors.redColor1.withValues(alpha: 0.20)
                        : AppColors.colorWith10Opacity,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'No',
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
