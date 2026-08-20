import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

enum ExtractionStatus { done, working, skeleton }

class ExtractionStatusItem extends StatelessWidget {
  final String title;
  final ExtractionStatus status;

  const ExtractionStatusItem({
    super.key,
    required this.title,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.sp),
      child: Row(
        children: [
          _buildLeadingIcon(),
          SizedBox(width: 12.sp),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.labelText.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: status == ExtractionStatus.skeleton
                    ? AppColors.TextFieldHintColor
                    : AppColors.titleTextColor,
              ),
            ),
          ),
          _buildTrailingBadge(),
        ],
      ),
    );
  }

  Widget _buildLeadingIcon() {
    switch (status) {
      case ExtractionStatus.done:
        return Container(
          padding: EdgeInsets.all(4.sp),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFE6F4EA), // Light green
          ),
          child: Icon(
            Icons.check,
            color: const Color(0xFF137333),
            size: 12.sp,
          ),
        );
      case ExtractionStatus.working:
        return Container(
          padding: EdgeInsets.all(4.sp),
          child: _SpinningSyncIcon(
            color: AppColors.stepperTextColor,
            size: 14.sp,
          ),
        );
      case ExtractionStatus.skeleton:
        return Container(
          margin: EdgeInsets.all(4.sp),
          width: 14.sp,
          height: 14.sp,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.TextFieldHintColor.withOpacity(0.5),
              width: 1.5,
            ),
          ),
        );
    }
  }

  Widget _buildTrailingBadge() {
    switch (status) {
      case ExtractionStatus.done:
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 4.sp),
          decoration: BoxDecoration(
            color: const Color(0xFFE6F4EA), // Light green
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Text(
            'Done',
            style: AppTextStyles.buttonText2.copyWith(
              fontSize: 10.sp,
              color: const Color(0xFF137333),
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      case ExtractionStatus.working:
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 4.sp),
          decoration: BoxDecoration(
            color: AppColors.stepperTextColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Text(
            'Working',
            style: AppTextStyles.buttonText2.copyWith(
              fontSize: 10.sp,
              color: AppColors.stepperTextColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      case ExtractionStatus.skeleton:
        return Shimmer.fromColors(
          baseColor: AppColors.colorF1F1F3,
          highlightColor: AppColors.whiteColor,
          child: Container(
            width: 45.sp,
            height: 22.sp,
            decoration: BoxDecoration(
              color: AppColors.colorF1F1F3,
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
        );
    }
  }
}

class _SpinningSyncIcon extends StatefulWidget {
  final Color color;
  final double size;

  const _SpinningSyncIcon({required this.color, required this.size});

  @override
  State<_SpinningSyncIcon> createState() => _SpinningSyncIconState();
}

class _SpinningSyncIconState extends State<_SpinningSyncIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: Icon(Icons.sync, color: widget.color, size: widget.size),
    );
  }
}

