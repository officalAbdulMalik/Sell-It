import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/utils/logout_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class LogoutBottomSheet extends StatelessWidget {
  const LogoutBottomSheet({super.key});

  static void show(BuildContext context) {
    AppBottomSheet.show(
      context: context,
      backgroundColor: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (BuildContext bottomSheetContext) {
        return const LogoutBottomSheet();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.sp, vertical: 20.sp),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40.sp,
            height: 4.sp,
            decoration: BoxDecoration(
              color: AppColors.borderOutlineColor,
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
          SizedBox(height: 24.sp),
          Text(
            context.l10n.confirmLogout,
            style: AppTextStyles.title2.copyWith(fontSize: 20.sp),
          ),
          SizedBox(height: 12.sp),
          Text(
            context.l10n.aboutToLogout,
            textAlign: TextAlign.center,
            style: AppTextStyles.description,
          ),
          SizedBox(height: 32.sp),
          Row(
            children: [
              Expanded(
                child: ButtonComponent(
                  text: context.l10n.cancel,
                  backgroundColor: Colors.transparent,
                  textColor: AppColors.blackTextColor,
                  showIconLeft: false,
                  showIcon: false,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              SizedBox(width: 16.sp),
              Expanded(
                child: ButtonComponent(
                  text: context.l10n.confirm,
                  showIconLeft: false,
                  showIcon: false,
                  backgroundColor: AppColors.stepperTextColor,
                  onPressed: () {
                    Navigator.pop(context);
                    LogoutHelper.logout(context);
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: 90.sp), // Extra space for persistent bottom bar
        ],
      ),
    );
  }
}
