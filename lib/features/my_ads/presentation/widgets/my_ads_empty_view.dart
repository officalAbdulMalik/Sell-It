import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MyAdsEmptyView extends StatelessWidget {
  final String tab;
  const MyAdsEmptyView({super.key, required this.tab});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 52.sp,
              color: AppColors.TextFieldHintColor,
            ),
            SizedBox(height: 12.h),
            Text(
              'No ${tab == 'All' ? '' : tab.toLowerCase()} ads yet',
              style: AppTextStyles.buttonText1.copyWith(
                color: AppColors.cardLightTextColor,
                fontSize: 14.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
