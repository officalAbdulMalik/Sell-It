import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/navigation/presentation/pages/main_navigation_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

/// A centered, animated success dialog shown immediately after an ad is
/// published. Both action buttons clear the create-ad stack and land the user
/// on the Home tab.
class AdPublishedSuccessDialog extends StatefulWidget {
  /// Title of the newly published ad — shown in the subtitle for context.
  final String adTitle;

  const AdPublishedSuccessDialog({super.key, required this.adTitle});

  @override
  State<AdPublishedSuccessDialog> createState() =>
      _AdPublishedSuccessDialogState();
}

class _AdPublishedSuccessDialogState extends State<AdPublishedSuccessDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
    );

    // Start the animation as soon as the dialog is shown.
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goHome(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const MainNavigationScreen(initialIndex: 0),
      ),
      (route) => false,
    );
  }

  void _goMyAds(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const MainNavigationScreen(initialIndex: 3),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 24.sp),
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          padding: EdgeInsets.fromLTRB(24.sp, 32.sp, 24.sp, 28.sp),
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 32,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Animated check-circle ────────────────────────────────────────
              ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  width: 80.sp,
                  height: 80.sp,
                  decoration: BoxDecoration(
                    color: AppColors.greenCheckColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Container(
                      width: 56.sp,
                      height: 56.sp,
                      decoration: BoxDecoration(
                        color: AppColors.greenCheckColor.withValues(
                          alpha: 0.20,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.greenCheckColor,
                        size: 40.sp,
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 20.sp),

              // ── Headline ────────────────────────────────────────────────────
              Text(
                context.l10n.adPublishedTitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.headerText.copyWith(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.titleTextColor,
                ),
              ),

              SizedBox(height: 8.sp),

              // ── Subtitle ────────────────────────────────────────────────────
              Text(
                context.l10n.adPublishedBody,
                textAlign: TextAlign.center,
                style: AppTextStyles.descriptions.copyWith(
                  fontSize: 13.sp,
                  color: AppColors.subtitleTextColor,
                  height: 1.5,
                ),
              ),

              SizedBox(height: 28.sp),

              // ── Primary CTA — My Ads ──────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 50.sp,
                child: ElevatedButton(
                  onPressed: () => _goMyAds(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.stepperTextColor,
                    foregroundColor: AppColors.whiteColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    context.l10n.myAds,
                    style: AppTextStyles.buttonText4.copyWith(
                      color: AppColors.whiteColor,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 12.sp),

              // ── Ghost CTA — Back to Home ──────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 46.sp,
                child: OutlinedButton(
                  onPressed: () => _goHome(context),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: AppColors.stepperTextColor.withValues(alpha: 0.30),
                      width: 1.2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    context.l10n.backToHome,
                    style: AppTextStyles.buttonText4.copyWith(
                      color: AppColors.stepperTextColor,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
