import 'package:cell_it/configs/color/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum ExtractionStatus { done, working, skeleton }

class ExtractionStatusItem extends StatelessWidget {
  final String title;
  final ExtractionStatus status;
  final bool showDivider;

  const ExtractionStatusItem({
    super.key,
    required this.title,
    required this.status,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 10.sp),
          child: Row(
            children: [
              _buildLeadingIcon(),
              SizedBox(width: 12.sp),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: status == ExtractionStatus.skeleton
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF1E293B),
                  ),
                ),
              ),
              _buildTrailingBadge(),
            ],
          ),
        ),
        if (showDivider)
          const Divider(
            color: Color(0xFFF1F5F9),
            height: 1,
            thickness: 1,
          ),
      ],
    );
  }

  Widget _buildLeadingIcon() {
    switch (status) {
      case ExtractionStatus.done:
        return Container(
          width: 20.sp,
          height: 20.sp,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFDCFCE7),
          ),
          child: Icon(
            Icons.check,
            color: const Color(0xFF16A34A),
            size: 13.sp,
          ),
        );
      case ExtractionStatus.working:
        return Container(
          width: 20.sp,
          height: 20.sp,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFEEF2FF),
          ),
          child: _SpinningSyncIcon(
            color: AppColors.stepperTextColor,
            size: 13.sp,
          ),
        );
      case ExtractionStatus.skeleton:
        return Container(
          width: 20.sp,
          height: 20.sp,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFFE2E8F0),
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
            color: const Color(0xFFDCFCE7),
            borderRadius: BorderRadius.circular(6.r),
          ),
          child: Text(
            'Done',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 11.sp,
              color: const Color(0xFF16A34A),
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      case ExtractionStatus.working:
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 4.sp),
          decoration: BoxDecoration(
            color: const Color(0xFFEEF2FF),
            borderRadius: BorderRadius.circular(6.r),
          ),
          child: Text(
            'Working',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 11.sp,
              color: AppColors.stepperTextColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      case ExtractionStatus.skeleton:
        return Container(
          width: 44.sp,
          height: 18.sp,
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(6.r),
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

