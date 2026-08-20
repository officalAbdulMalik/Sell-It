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
      padding: EdgeInsets.fromLTRB(
        14.sp,
        isLandscape ? 12 : 16.sp,
        16.sp,
        isLandscape ? 16 : 32.sp,
      ),
      decoration: BoxDecoration(
        color: AppColors.whiteColor.withValues(alpha: 0.96),
        border: Border(
          top: BorderSide(
            color: AppColors.whiteColor.withValues(alpha: 0.07),
            width: 1.sp,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 1,
            child: SizedBox(
              height: isLandscape ? 52 : 44.sp,
              child: ElevatedButton.icon(
                onPressed: onCallTapped,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blackTextColor,
                  foregroundColor: AppColors.whiteColor,
                  elevation: 0,
                  shadowColor: AppColors.blackTextColor.withValues(alpha: 0.35),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13.r),
                  ),
                ),
                icon: Image.asset(
                  AppImages.phone,
                  height: isLandscape ? 13 : 14.sp,
                  width: isLandscape ? 13 : 14.sp,
                ),
                label: Text(
                  'Call',
                  style: AppTextStyles.buttonText4.copyWith(
                    color: AppColors.whiteColor,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.sp),
          Expanded(
            flex: 2,
            child: SizedBox(
              height: isLandscape ? 52 : 44.sp,
              child: ElevatedButton.icon(
                onPressed: isChatLoading ? null : onChatTapped,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.stepperTextColor,
                  foregroundColor: AppColors.whiteColor,
                  elevation: 0,
                  shadowColor: AppColors.stepperTextColor.withValues(
                    alpha: 0.35,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13.r),
                  ),
                ),
                icon: isChatLoading
                    ? SizedBox(
                        width: isLandscape ? 14 : 14.sp,
                        height: isLandscape ? 14 : 14.sp,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.whiteColor,
                        ),
                      )
                    : Image.asset(
                        AppImages.chatbuttonicon,
                        height: isLandscape ? 13 : 14.63.sp,
                        width: isLandscape ? 13 : 14.63.sp,
                      ),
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
