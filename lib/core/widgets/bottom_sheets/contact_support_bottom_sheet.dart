import 'dart:ui';

import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ContactSupportBottomSheet extends StatefulWidget {
  const ContactSupportBottomSheet({super.key});

  @override
  State<ContactSupportBottomSheet> createState() =>
      _ContactSupportBottomSheetState();
}

class _ContactSupportBottomSheetState extends State<ContactSupportBottomSheet> {
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboardHeight),
      child: Container(
        constraints: BoxConstraints(maxHeight: screenHeight * 0.9),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            Flexible(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                children: [
                  Text(
                    'Subject',
                    style: AppTextStyles.title2.copyWith(
                      fontWeight: FontWeight.w400,
                      color: AppColors.color1E1E1E,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  _buildTextField(
                    controller: _subjectController,
                    hint: 'Describe your issue',
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    'Message',
                    style: AppTextStyles.title2.copyWith(
                      fontWeight: FontWeight.w400,
                      color: AppColors.color1E1E1E,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  _buildTextField(
                    controller: _messageController,
                    hint: 'Please describe your issue in detail...',
                    maxLines: 6,
                  ),
                  SizedBox(height: 20.h),
                  _buildAddAttachmentBox(),
                  SizedBox(height: 32.h),
                ],
              ),
            ),
            Divider(color: AppColors.borderOutlineColor, thickness: 1.w),
            _buildBottomButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 38.w,
              height: 5.h,
              margin: EdgeInsets.only(bottom: 16.h),
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(3.r),
              ),
            ),
          ),
          // Back + Title row
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Image.asset(
                  AppImages.arrowleft,
                  width: 24.w,
                  height: 24.h,
                ),
              ),
              SizedBox(width: 12.w),
              Text('Contact Support', style: AppTextStyles.headerText),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: AppColors.borderDashedOutlineColor,
          width: 1.2,
        ),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        style: AppTextStyles.description1.copyWith(
          color: AppColors.titleTextColor,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 14.w,
            vertical: 13.h,
          ),
          hintText: hint,
          hintStyle: AppTextStyles.bodyMedium18,
        ),
      ),
    );
  }

  Widget _buildAddAttachmentBox() {
    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        onTap: () {
          // TODO: open file picker
        },
        child: CustomPaint(
          painter: _DashedBorderPainter(
            borderRadius: 12.r,
            color: AppColors.borderDashedOutlineColor,
            dashWidth: 6,
            dashSpace: 4,
            strokeWidth: 1.5,
          ),
          child: SizedBox(
            width: 80.w,
            height: 80.w,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(AppImages.attach, width: 20.w, height: 20.h),
                SizedBox(height: 4.h),
                Text(
                  'Add',
                  style: AppTextStyles.buttonText1.copyWith(
                    color: AppColors.attachColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 28.h),
      color: AppColors.whiteColor,
      child: SizedBox(
        width: double.infinity,
        height: 54.h,
        child: ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.stepperTextColor,
            foregroundColor: AppColors.whiteColor,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
          child: Text(
            'Send Request',
            style: AppTextStyles.description1.copyWith(
              color: AppColors.whiteColor,

              fontSize: 15.sp,
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom painter to draw a dashed border around a rounded rectangle.
class _DashedBorderPainter extends CustomPainter {
  final double borderRadius;
  final Color color;
  final double dashWidth;
  final double dashSpace;
  final double strokeWidth;

  const _DashedBorderPainter({
    required this.borderRadius,
    required this.color,
    required this.dashWidth,
    required this.dashSpace,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        strokeWidth / 2,
        strokeWidth / 2,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      Radius.circular(borderRadius),
    );

    final path = Path()..addRRect(rrect);
    final PathMetrics metrics = path.computeMetrics();

    for (final PathMetric metric in metrics) {
      double distance = 0;
      while (distance < metric.length) {
        final extracted = metric.extractPath(distance, distance + dashWidth);
        canvas.drawPath(extracted, paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.dashWidth != dashWidth ||
      oldDelegate.dashSpace != dashSpace;
}
