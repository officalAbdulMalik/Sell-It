import 'dart:io';

import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/support/data/repository/contact_support_repository.dart';
import 'package:cell_it/features/support/presentation/bloc/contact_support_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

class ContactSupportBottomSheet extends StatelessWidget {
  const ContactSupportBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ContactSupportBloc(repository: ContactSupportRepository()),
      child: const _ContactSupportView(),
    );
  }
}

// ─── View ─────────────────────────────────────────────────────────────────────

class _ContactSupportView extends StatefulWidget {
  const _ContactSupportView();

  @override
  State<_ContactSupportView> createState() => _ContactSupportViewState();
}

class _ContactSupportViewState extends State<_ContactSupportView> {
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  XFile? _attachment;

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  // ─── Helpers ────────────────────────────────────────────────────────────────

  Future<void> _pickAttachment() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final file = File(picked.path);
      final sizeInBytes = await file.length();
      if (sizeInBytes > 5 * 1024 * 1024) {
        if (mounted) {
          _showTopSnackBar(context, 'Attachment must be under 5MB.');
        }
        return;
      }
      final extension = picked.path.split('.').last.toLowerCase();
      if (!['jpg', 'jpeg', 'png'].contains(extension)) {
        if (mounted) {
          _showTopSnackBar(context, 'Only JPG and PNG formats are allowed.');
        }
        return;
      }
      setState(() => _attachment = picked);
    }
  }

  void _removeAttachment() => setState(() => _attachment = null);

  void _showTopSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        dismissDirection: DismissDirection.up,
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).size.height - 150,
          left: 20,
          right: 20,
        ),
      ),
    );
  }

  void _submit(BuildContext context) {
    final subject = _subjectController.text.trim();
    final message = _messageController.text.trim();

    if (subject.isEmpty || message.isEmpty) {
      _showTopSnackBar(context, 'Please fill in subject and message.');
      return;
    }

    context.read<ContactSupportBloc>().add(
      SubmitSupportRequest(
        subject: subject,
        message: message,
        // In a real app the XFile would be uploaded first and the URL
        // returned here. For now we pass the local path as placeholder.
        attachmentUrl: _attachment?.path,
      ),
    );
  }

  // ─── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return BlocListener<ContactSupportBloc, ContactSupportState>(
      listener: (context, state) {
        if (state.status == ContactSupportStatus.success) {
          Navigator.pop(context);
          _showTopSnackBar(context, 'Request sent successfully!');
        } else if (state.status == ContactSupportStatus.failure) {
          _showTopSnackBar(
            context,
            state.errorMessage ?? 'Something went wrong.',
          );
          context.read<ContactSupportBloc>().add(const ResetSupportState());
        }
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.pop(context),
        child: Padding(
          padding: EdgeInsets.only(top: 139.h),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              decoration: BoxDecoration(
                color: AppColors.whiteColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
              ),
              child: AnimatedPadding(
                duration: const Duration(milliseconds: 150),
                curve: Curves.easeOut,
                padding: EdgeInsets.only(bottom: keyboardHeight),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 5.h),
                    Center(
                      child: Container(
                        width: 36.w,
                        height: 5.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                      ),
                    ),
                    _buildHeader(context),
                    Flexible(
                      child: ListView(
                        padding: EdgeInsets.symmetric(
                          horizontal: 24.w,
                          vertical: 10.h,
                        ),
                        children: [
                          _buildLabel('Subject'),
                          SizedBox(height: 10.h),
                          _buildTextField(
                            controller: _subjectController,
                            hint: 'Describe your issue',
                            maxLength: 100,
                            hasShadow: true,
                            borderColor: AppColors.borderOutlineColor,
                          ),
                          SizedBox(height: 18.h),
                          _buildLabel('Message'),
                          SizedBox(height: 8.h),
                          _buildTextField(
                            controller: _messageController,
                            hint: 'Please describe your issue in detail...',
                            maxLines: 6,
                            maxLength: 1000,
                            hasShadow: false,
                            borderColor: AppColors.borderDashedOutlineColor,
                          ),
                          SizedBox(height: 18.h),
                          _buildAttachmentSection(),
                          SizedBox(height: 32.h),
                        ],
                      ),
                    ),
                    Divider(
                      color: AppColors.borderOutlineColor,
                      thickness: 1.w,
                    ),
                    _buildBottomButton(context),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─── Widgets ────────────────────────────────────────────────────────────────

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 24.w, 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Back + Title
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
              SizedBox(width: 9.w),
              Text('Contact Support', style: AppTextStyles.headerText),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: AppTextStyles.title2.copyWith(
        fontWeight: FontWeight.w600,
        fontSize: 14.sp,
        color: AppColors.attachColor,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    int? maxLength,
    bool hasShadow = false,
    Color? borderColor,
  }) {
    return Container(
      height: maxLines == 1 ? 48.h : null,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: borderColor ?? AppColors.borderOutlineColor,
          width: 1,
        ),
        boxShadow: hasShadow
            ? [
                BoxShadow(
                  color: AppColors.blackColor.withValues(alpha: 0.05),
                  blurRadius: 2,
                  spreadRadius: 0,
                  offset: const Offset(0, 1),
                ),
              ]
            : null,
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        minLines: maxLines,
        maxLength: maxLength,
        style: AppTextStyles.bodyMedium17,
        decoration: InputDecoration(
          border: InputBorder.none,
          counterText: '', // Hide default counter to keep design clean
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 14.h,
          ),
          hintText: hint,
          hintStyle: AppTextStyles.bodyMedium16.copyWith(
            fontSize: 15.sp,
            color: AppColors.TextFieldHintColor,
          ),
        ),
      ),
    );
  }

  Widget _buildAttachmentSection() {
    if (_attachment != null) {
      // Preview the selected image with a remove button
      return Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: Image.file(
              File(_attachment!.path),
              width: 80.w,
              height: 80.w,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: GestureDetector(
              onTap: _removeAttachment,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                padding: EdgeInsets.all(4.w),
                child: Icon(Icons.close, color: Colors.white, size: 14.sp),
              ),
            ),
          ),
        ],
      );
    }

    // Empty state — dashed "Add" box
    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        onTap: _pickAttachment,
        child: CustomPaint(
          painter: _DashedBorderPainter(
            borderRadius: 8.r,
            color: AppColors.borderDashedOutlineColor,
            dashWidth: 6,
            dashSpace: 4,
            strokeWidth: 1.5,
          ),
          child: SizedBox(
            width: 75.w,
            height: 74.h,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(AppImages.attach, width: 20.w, height: 20.h),
                SizedBox(height: 4.h),
                Text(
                  'Add',
                  style: AppTextStyles.bodyMedium16.copyWith(
                    fontSize: 14.sp,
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

  Widget _buildBottomButton(BuildContext context) {
    return BlocBuilder<ContactSupportBloc, ContactSupportState>(
      builder: (context, state) {
        final isLoading = state.status == ContactSupportStatus.loading;

        return Container(
          padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 24.h),
          color: AppColors.whiteColor,
          child: SizedBox(
            width: double.infinity,
            height: 47.h,
            child: ElevatedButton(
              onPressed: isLoading ? null : () => _submit(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.stepperTextColor,
                foregroundColor: AppColors.whiteColor,
                // disabledBackgroundColor: AppColors.stepperTextColor.withOpacity(
                //   0.6,
                // ),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: isLoading
                  ? SizedBox(
                      width: 22.w,
                      height: 22.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.whiteColor,
                      ),
                    )
                  : Text(
                      'Send Request',
                      style: AppTextStyles.description1.copyWith(
                        color: AppColors.whiteColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}

// ─── Dashed border painter ────────────────────────────────────────────────────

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

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + dashWidth),
          paint,
        );
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.color != color ||
      old.dashWidth != dashWidth ||
      old.dashSpace != dashSpace;
}
