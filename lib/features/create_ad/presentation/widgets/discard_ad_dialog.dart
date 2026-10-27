import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

/// Confirmation dialog shown when the user attempts to exit the ad creation flow.
class DiscardAdDialog extends StatelessWidget {
  const DiscardAdDialog({super.key});

  static Future<bool> show(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const DiscardAdDialog(),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    const redColor = Color(0xFFEF4444);
    const lightPinkColor = Color(0xFFFFECEB);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 28.sp),
      child: Container(
        padding: EdgeInsets.fromLTRB(26.sp, 28.sp, 26.sp, 28.sp),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Red Exclamation Circle ───────────────────────────────────────
            Container(
              width: 80.sp,
              height: 80.sp,
              decoration: BoxDecoration(
                color: redColor,
                shape: BoxShape.circle,
                // boxShadow: [
                //   BoxShadow(
                //     color: redColor.withValues(alpha: 0.25),
                //     blurRadius: 16,
                //     offset: const Offset(0, 4),
                //   ),
                // ],
              ),
              child: Center(
                child: Text(
                  '!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 44.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.0,
                  ),
                ),
              ),
            ),

            SizedBox(height: 20.sp),

            // ── Title ────────────────────────────────────────────────────────
            Text(
              context.l10n.discardAdConfirm,
              textAlign: TextAlign.center,
              style: AppTextStyles.headerText.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.deleteMessageTextColor,
                height: 1.3,
              ),
            ),

            SizedBox(height: 10.sp),

            // ── Subtitle ─────────────────────────────────────────────────────
            Text(
              context.l10n.loseEverythingAdded,
              textAlign: TextAlign.center,
              style: AppTextStyles.descriptions.copyWith(
                fontSize: 12.sp,
                color: AppColors.deletecontentTextColor,
                height: 1.4,
              ),
            ),

            SizedBox(height: 15.sp),

            // ── "Yes" Button (Discard) ───────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 48.sp,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: redColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  context.l10n.yes,
                  style: AppTextStyles.buttonText.copyWith(
                    color: Colors.white,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            SizedBox(height: 15.sp),

            // ── "No" Button (Keep editing) ───────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 48.sp,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.redColor1.withValues(alpha: 0.20),
                  foregroundColor: redColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  context.l10n.noBtn,
                  style: AppTextStyles.buttonText.copyWith(
                    color: redColor,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
