import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class MyAdTabletOptionsMenu {
  static Future<void> show({
    required BuildContext context,
    required BuildContext buttonContext,
    required VoidCallback onEdit,
    required VoidCallback onPromote,
    required VoidCallback onPause,
    required VoidCallback onReactivate,
    required VoidCallback onMarkSold,
    required VoidCallback onDelete,
  }) async {
    final RenderBox? renderBox = buttonContext.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final overlayState = Overlay.maybeOf(context);
    final RenderBox? overlay =
        overlayState?.context.findRenderObject() as RenderBox?;
    if (overlay == null) return;

    final Offset topLeft = renderBox.localToGlobal(
      Offset.zero,
      ancestor: overlay,
    );
    final Offset bottomRight = renderBox.localToGlobal(
      renderBox.size.bottomRight(Offset.zero),
      ancestor: overlay,
    );

    final isTablet = Responsive.isTablet(context);
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromLTRB(
        topLeft.dx - (isTablet ? 160.sp : 120.sp),
        bottomRight.dy + (isTablet ? 4.sp : 8.sp),
        bottomRight.dx,
        bottomRight.dy + (isTablet ? 4.sp : 8.sp),
      ),
      Offset.zero & overlay.size,
    );

    final result = await showMenu<String>(
      context: context,
      color: AppColors.whiteColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      position: position,
      items: [
        _buildPopupOption(context, 'edit', 'Edit Ad', AppImages.editAd),
        // ─── HIDDEN: Promote Ad — feature not released (no backend endpoints yet). Restore by uncommenting.
        // _buildPopupOption(
          // context,
          // 'promote',
          // context.l10n.promoteAd,
          // AppImages.promoteAd,
        // ),
        _buildPopupOption(context, 'pause', 'Pause Ad', AppImages.pauseAd),
        _buildPopupOption(
          context,
          'reactivate',
          context.l10n.reactivateAd,
          AppImages.reactive,
        ),
        _buildPopupOption(
          context,
          'sold',
          context.l10n.markAsSold,
          AppImages.markasSold,
        ),
        _buildPopupOption(
          context,
          'delete',
          context.l10n.deleteAd,
          AppImages.deleteIcon,
          isDestructive: true,
        ),
      ],
    );

    if (result != null && context.mounted) {
      switch (result) {
        case 'edit':
          onEdit();
          break;
        case 'promote':
          onPromote();
          break;
        case 'pause':
          onPause();
          break;
        case 'reactivate':
          onReactivate();
          break;
        case 'sold':
          onMarkSold();
          break;
        case 'delete':
          onDelete();
          break;
      }
    }
  }

  static PopupMenuItem<String> _buildPopupOption(
    BuildContext context,
    String value,
    String label,
    String imagePath, {
    bool isDestructive = false,
  }) {
    final isTablet = Responsive.isTablet(context);
    return PopupMenuItem<String>(
      value: value,
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 14.sp : 16.sp,
        vertical: 8.sp,
      ),
      height: isTablet ? 44.sp : 48.sp,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: isTablet ? 30.sp : 32.sp,
            height: isTablet ? 30.sp : 32.sp,
            decoration: BoxDecoration(
              color: isDestructive
                  ? AppColors.bannerColor1
                  : const Color(0xFFF1F1F1),
              borderRadius: BorderRadius.circular(isTablet ? 8.r : 10.r),
            ),
            padding: EdgeInsets.all(isTablet ? 6.sp : 8.sp),
            child: Image.asset(
              imagePath,
              color: isDestructive
                  ? AppColors.redColor1
                  : AppColors.titleTextColor,
            ),
          ),
          SizedBox(width: isTablet ? 10.sp : 12.sp),
          Text(
            label,
            style: AppTextStyles.bodyMedium19.copyWith(
              fontSize: isTablet ? 13.sp : 14.sp,
              fontWeight: FontWeight.w600,
              color: isDestructive
                  ? AppColors.redColor1
                  : AppColors.titleTextColor,
            ),
          ),
          SizedBox(width: isTablet ? 16.sp : 24.sp),
        ],
      ),
    );
  }
}
