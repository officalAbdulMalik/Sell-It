import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/routes/routes_name.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Shows a bottom-sheet asking the guest to log in or sign up.
Future<void> showAuthRequiredDialog(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => const _AuthRequiredSheet(),
  );
}

class _AuthRequiredSheet extends StatelessWidget {
  const _AuthRequiredSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 40.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: AppColors.ScrollColor,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 24.h),
          // Lock icon
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.stepperTextColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.lock_outline_rounded,
              color: AppColors.stepperTextColor,
              size: 32.sp,
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            'Sign In Required',
            style: AppTextStyles.title4,
          ),
          SizedBox(height: 8.h),
          Text(
            'You need to be logged in to perform this action. Join thousands of buyers and sellers on Sell It!',
            textAlign: TextAlign.center,
            style: AppTextStyles.description,
          ),
          SizedBox(height: 28.h),
          // Login button (primary)
          SizedBox(
            width: double.infinity,
            height: 50.h,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, RoutesName.login);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.stepperTextColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 0,
              ),
              child: Text(
                'Log In',
                style: AppTextStyles.buttonText2.copyWith(
                  color: AppColors.whiteColor,
                  fontSize: 15.sp,
                ),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          // Sign up button (outline)
          SizedBox(
            width: double.infinity,
            height: 50.h,
            child: OutlinedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, RoutesName.signUp);
              },
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.stepperTextColor, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                'Create an Account',
                style: AppTextStyles.buttonText2.copyWith(
                  color: AppColors.stepperTextColor,
                  fontSize: 15.sp,
                ),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          // Cancel
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Maybe Later',
              style: AppTextStyles.description.copyWith(
                color: AppColors.TabColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
