import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/leave_ad_creation_dialog.dart';

class CustomStepAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final int currentStep;
  final int totalSteps;
  final VoidCallback? onBackPressed;

  const CustomStepAppBar({
    super.key,
    required this.title,
    required this.currentStep,
    required this.totalSteps,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: Image.asset(AppImages.arrowleft, height: 24.h, width: 24.w),
        onPressed:
            onBackPressed ??
            () {
              if (currentStep == 1) {
                showDialog(
                  context: context,
                  builder: (context) => const LeaveAdCreationDialog(),
                );
              } else {
                Navigator.of(context).pop();
              }
            },
      ),
      title: Text(
        title,
        style: AppTextStyles.buttonText1.copyWith(
          fontSize: 18.sp,
          color: AppColors.blackTextColor,
        ),
      ),
      actions: [
        Center(
          child: Container(
            margin: EdgeInsets.only(right: 16.w),
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: AppColors.colorWith10Opacity,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              '$currentStep / $totalSteps',
              style: AppTextStyles.cardText2,
            ),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(4.0),
        child: LinearProgressIndicator(
          value: currentStep / totalSteps,
          backgroundColor: AppColors.ScrollColor,
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.stepperTextColor),
          minHeight: 2.h,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 4.0);
}
