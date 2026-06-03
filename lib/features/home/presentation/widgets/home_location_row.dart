import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/widgets/bottom_sheets/locations_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeLocationRow extends StatelessWidget {
  const HomeLocationRow({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => const LocationsBottomSheet(),
        );
      },
      child: Row(
        children: [
          Image.asset(AppImages.locationIcon, width: 12.w, height: 12.h),
          SizedBox(width: 4.w),
          Text(
            'Peshawar, Pakistan',
            style: AppTextStyles.buttonText.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.blackTextColor,
            ),
          ),
          SizedBox(width: 4.w),
          Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18.sp,
            color: AppColors.stepperTextColor,
          ),
        ],
      ),
    );
  }
}
