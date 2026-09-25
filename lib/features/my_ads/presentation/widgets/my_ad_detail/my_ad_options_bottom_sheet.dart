import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/bottom_sheet_option.dart';

class MyAdOptionsBottomSheet {
  static void show({
    required BuildContext context,
    required VoidCallback onEdit,
    required VoidCallback onPromote,
    required VoidCallback onPause,
    required VoidCallback onReactivate,
    required VoidCallback onMarkSold,
    required VoidCallback onDelete,
  }) {
    AppBottomSheet.show(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.whiteColor,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetContext) {
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 5.sp),
              Center(
                child: Container(
                  width: 36.sp,
                  height: 5.sp,
                  decoration: BoxDecoration(
                    color: AppColors.ScrollColor,
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                ),
              ),
              SizedBox(height: 12.sp),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.sp),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(sheetContext),
                      child: Image.asset(
                        AppImages.arrowleft,
                        width: 24.sp,
                        height: 24.sp,
                      ),
                    ),
                    SizedBox(width: 28.sp),
                    Text('Options', style: AppTextStyles.headerText),
                  ],
                ),
              ),
              SizedBox(height: 20.sp),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 42.sp),
                child: Column(
                  children: [
                    BottomSheetOption(
                      imagePath: AppImages.editAd,
                      label: 'Edit Ad',
                      onTap: () {
                        Navigator.pop(sheetContext);
                        onEdit();
                      },
                    ),
                    BottomSheetOption(
                      imagePath: AppImages.promoteAd,
                      label: 'Promote Ad',
                      onTap: () {
                        Navigator.pop(sheetContext);
                        onPromote();
                      },
                    ),
                    BottomSheetOption(
                      imagePath: AppImages.pauseAd,
                      label: 'Pause Ad',
                      onTap: () {
                        Navigator.pop(sheetContext);
                        onPause();
                      },
                    ),
                    BottomSheetOption(
                      imagePath: AppImages.reactive,
                      label: 'Reactivate Ad',
                      onTap: () {
                        Navigator.pop(sheetContext);
                        onReactivate();
                      },
                    ),
                    BottomSheetOption(
                      imagePath: AppImages.markasSold,
                      label: 'Mark as Sold',
                      onTap: () {
                        Navigator.pop(sheetContext);
                        onMarkSold();
                      },
                    ),
                    BottomSheetOption(
                      imagePath: AppImages.deleteIcon,
                      label: 'Delete Ad',
                      isDestructive: true,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        onDelete();
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: 35.sp),
            ],
          ),
        );
      },
    );
  }
}
