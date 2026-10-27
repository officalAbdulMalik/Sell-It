import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

/// Animated three-dot loading indicator for buttons.
/// Dots pulse in sequence with a staggered fade animation.
class ThreeDotLoading extends StatefulWidget {
  final Color color;
  final double dotSize;
  const ThreeDotLoading({
    super.key,
    this.color = Colors.white,
    this.dotSize = 6,
  });

  @override
  State<ThreeDotLoading> createState() => _ThreeDotLoadingState();
}

class _ThreeDotLoadingState extends State<ThreeDotLoading>
    with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;
  late final List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      3,
      (i) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 400),
      ),
    );
    _animations = _controllers
        .map(
          (c) => Tween<double>(
            begin: 0.3,
            end: 1.0,
          ).animate(CurvedAnimation(parent: c, curve: Curves.easeInOut)),
        )
        .toList();

    // Stagger each dot by 150ms then repeat
    for (int i = 0; i < 3; i++) {
      Future.delayed(Duration(milliseconds: i * 150), () {
        if (mounted) {
          _controllers[i].repeat(reverse: true);
        }
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: widget.dotSize * 0.25),
          child: FadeTransition(
            opacity: _animations[i],
            child: Container(
              width: widget.dotSize,
              height: widget.dotSize,
              decoration: BoxDecoration(
                color: widget.color,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      }),
    );
  }
}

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
                  context.l10n.callBtn,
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
                    ? const ThreeDotLoading()
                    : Image.asset(
                        AppImages.chatbuttonicon,
                        height: isLandscape ? 13 : 14.63.sp,
                        width: isLandscape ? 13 : 14.63.sp,
                      ),
                label: Text(
                  context.l10n.chatBtn,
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
