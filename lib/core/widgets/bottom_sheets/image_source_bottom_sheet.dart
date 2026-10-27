import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class ImageSourceBottomSheet {
  static void show({
    required BuildContext context,
    required Function(ImageSource) onImageSourceSelected,
  }) {
    AppBottomSheet.show(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext ctx) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24.r),
              topRight: Radius.circular(24.r),
            ),
          ),
          padding: EdgeInsets.symmetric(vertical: 24.sp, horizontal: 16.sp),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.selectImageSource,
                style: AppTextStyles.title2.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 20.sp),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(ctx);
                      onImageSourceSelected(ImageSource.camera);
                    },
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.all(16.sp),
                          decoration: BoxDecoration(
                            color: AppColors.stepperTextColor.withValues(
                              alpha: 0.1,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.camera_alt,
                            color: AppColors.stepperTextColor,
                            size: 32.sp,
                          ),
                        ),
                        SizedBox(height: 8.sp),
                        Text(
                          context.l10n.camera,
                          style: AppTextStyles.profileTitle,
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(ctx);
                      onImageSourceSelected(ImageSource.gallery);
                    },
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.all(16.sp),
                          decoration: BoxDecoration(
                            color: AppColors.stepperTextColor.withValues(
                              alpha: 0.1,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.photo_library,
                            color: AppColors.stepperTextColor,
                            size: 32.sp,
                          ),
                        ),
                        SizedBox(height: 8.sp),
                        Text(
                          context.l10n.gallery,
                          style: AppTextStyles.profileTitle,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.sp),
            ],
          ),
        );
      },
    );
  }
}
