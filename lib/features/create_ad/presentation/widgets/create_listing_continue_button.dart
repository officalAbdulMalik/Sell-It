import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';

/// Full-width "Continue" / "Retry upload" / "Uploading media..." action button.
class CreateListingContinueButton extends StatelessWidget {
  final bool isBusy;
  final bool isFailed;
  final VoidCallback onContinue;
  final VoidCallback onRetry;

  const CreateListingContinueButton({
    super.key,
    required this.isBusy,
    required this.isFailed,
    required this.onContinue,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isBusy
            ? null
            : isFailed
            ? onRetry
            : onContinue,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.stepperTextColor,
          disabledBackgroundColor: AppColors.stepperTextColor.withValues(
            alpha: 0.6,
          ),
          elevation: 0,
          padding: EdgeInsets.symmetric(vertical: 14.sp),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.r),
          ),
        ),
        child: isBusy
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 18.sp,
                    height: 18.sp,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 10.sp),
                  Text(
                    'Uploading media…',
                    style: AppTextStyles.buttonText4.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ],
              )
            : Text(
                isFailed ? 'Retry upload' : 'Continue',
                style: AppTextStyles.buttonText4.copyWith(
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}
