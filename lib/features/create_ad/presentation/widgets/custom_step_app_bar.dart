import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/leave_ad_creation_dialog.dart';

class CustomStepAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final int currentStep;
  final int totalSteps;

  const CustomStepAppBar({
    super.key,
    required this.title,
    required this.currentStep,
    required this.totalSteps,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.titleTextColor),
        onPressed: () {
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
        style: AppTextStyles.labelText1.copyWith(
          fontSize: 18.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        Center(
          child: Container(
            margin: EdgeInsets.only(right: 16.w),
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              '$currentStep / $totalSteps',
              style: AppTextStyles.buttonText2.copyWith(
                fontSize: 12.sp,
                color: AppColors.primaryColor,
              ),
            ),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(4.0),
        child: LinearProgressIndicator(
          value: currentStep / totalSteps,
          backgroundColor: AppColors.ScrollColor,
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
          minHeight: 2.h,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 4.0);
}
