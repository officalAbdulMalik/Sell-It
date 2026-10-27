import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/components/three_dot_loading.dart';

class SocialButtonComponent extends StatelessWidget {
  final String image;
  final String text;
  final VoidCallback? onTap;
  final bool isLoading;

  const SocialButtonComponent({
    super.key,
    required this.image,
    required this.text,
    this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: AppColors.borderOutlineColor),
          boxShadow: [
            BoxShadow(
              offset: Offset(0, 1),
              blurRadius: 2,
              spreadRadius: 0,
              color: AppColors.black5pacity,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: isLoading
              ? [ThreeDotLoading(color: AppColors.stepperTextColor, size: 8.r)]
              : [
                  Image.asset(image, width: 24.r, height: 24.r),
                  SizedBox(width: 8.sp),
                  Flexible(
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.buttonText2.copyWith(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.titleTextColor,
                      ),
                    ),
                  ),
                ],
        ),
      ),
    );
  }
}
