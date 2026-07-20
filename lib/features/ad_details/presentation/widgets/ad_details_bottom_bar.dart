import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdDetailsBottomBar extends StatelessWidget {
  final VoidCallback? onChatTapped;
  final VoidCallback? onCallTapped;
  final bool isChatLoading;

  const AdDetailsBottomBar({
    super.key,
    this.onChatTapped,
    this.onCallTapped,
    this.isChatLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, isLandscape ? 12 : 16.h, 16.w, isLandscape ? 16 : 32.h),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        border: Border(
          top: BorderSide(color: const Color(0xFFF1F5F9), width: 1.h),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 1,
            child: SizedBox(
              height: isLandscape ? 52 : 52.h,
              child: ElevatedButton.icon(
                onPressed: onCallTapped,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blackTextColor,
                  foregroundColor: AppColors.whiteColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                icon: Image.asset(AppImages.phone, height: isLandscape ? 13 : 13.h, width: isLandscape ? 13 : 13.w),
                label: Text(
                  'Call',
                  style: AppTextStyles.buttonText4.copyWith(
                    color: AppColors.whiteColor,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            flex: 2,
            child: SizedBox(
              height: isLandscape ? 52 : 52.h,
              child: ElevatedButton.icon(
                onPressed: isChatLoading ? null : onChatTapped,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.stepperTextColor,
                  foregroundColor: AppColors.whiteColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                icon: isChatLoading
                    ? SizedBox(
                        width: isLandscape ? 14 : 14.w,
                        height: isLandscape ? 14 : 14.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.whiteColor,
                        ),
                      )
                    : Image.asset(AppImages.chats, height: isLandscape ? 13 : 13.h, width: isLandscape ? 13 : 13.w),
                label: Text(
                  'Chat',
                  style: AppTextStyles.buttonText4.copyWith(
                    color: AppColors.whiteColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
