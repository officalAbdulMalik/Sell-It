import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/report/data/repository/report_repository.dart';
import 'package:cell_it/features/report/presentation/bloc/report_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/responsive.dart';

class ReportAdBottomSheet extends StatelessWidget {
  /// The ID of the user who owns the reported ad.
  final String reportedUserId;

  const ReportAdBottomSheet({super.key, required this.reportedUserId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReportBloc(repository: ReportRepository()),
      child: _ReportAdView(reportedUserId: reportedUserId),
    );
  }
}

// ─── View ─────────────────────────────────────────────────────────────────────

class _ReportAdView extends StatefulWidget {
  final String reportedUserId;
  const _ReportAdView({required this.reportedUserId});

  @override
  State<_ReportAdView> createState() => _ReportAdViewState();
}

class _ReportAdViewState extends State<_ReportAdView> {
  int _selectedIndex = 0;
  final _commentController = TextEditingController();

  static const List<String> _reasons = [
    'Misleading or inaccurate photos',
    'Wrong price listed',
    'Item already sold',
    'Spam or duplicate listing',
    'Prohibited or illegal item',
    'Possible scam',
    'Other',
  ];

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _showTopSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).size.height - 120.h,
          left: 20.w,
          right: 20.w,
        ),
        backgroundColor: isError
            ? AppColors.reportColor
            : AppColors.stepperTextColor,
      ),
    );
  }

  void _submit(BuildContext context) {
    if (_commentController.text.trim().isEmpty) {
      _showTopSnackBar(context, 'Please enter a message.', isError: true);
      return;
    }

    context.read<ReportBloc>().add(
      SubmitReport(
        reportedUserId: widget.reportedUserId,
        reason: _reasons[_selectedIndex],
        comment: _commentController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ReportBloc, ReportState>(
      listener: (_, state) {
        if (state.status == ReportStatus.success) {
          Navigator.of(
            context,
          ).pop(); // closes the sheet so the snackbar is visible!
          _showTopSnackBar(context, 'Report submitted successfully.');
        } else if (state.status == ReportStatus.failure) {
          Navigator.of(
            context,
          ).pop(); // closes the sheet so the snackbar is visible!
          _showTopSnackBar(
            context,
            state.errorMessage ?? 'Something went wrong.',
            isError: true,
          );
        }
      },
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.symmetric(
          horizontal: Responsive.isTablet(context)
              ? 0
              : 0, // Handled by AppBottomSheet insetPadding
        ),
        height: MediaQuery.of(context).size.height - 152.h,
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: Responsive.isTablet(context)
              ? BorderRadius.circular(16.r)
              : BorderRadius.vertical(top: Radius.circular(32.r)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 5.h),
            Center(
              child: Container(
                height: 3.h,
                width: 36.w,
                decoration: BoxDecoration(
                  color: AppColors.ScrollColor,
                  borderRadius: BorderRadius.circular(100.r),
                ),
              ),
            ),
            _buildHeader(context),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
                children: [
                  Text(
                    'Message',
                    style: AppTextStyles.title2.copyWith(
                      fontWeight: FontWeight.w400,
                      color: AppColors.color1E1E1E,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  _buildTextField(),
                  SizedBox(height: 10.h),
                  ..._reasons.asMap().entries.map(
                    (e) => _buildRadioOption(title: e.value, index: e.key),
                  ),
                  SizedBox(height: 40.h),
                ],
              ),
            ),
            _buildBottomButton(context),
          ],
        ),
      ),
    );
  }

  // ─── Widgets ──────────────────────────────────────────────────────────────

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 11.h, 24.w, 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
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
              Text('Report this Ad', style: AppTextStyles.headerText),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextField() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppColors.borderDashedOutlineColor),
      ),
      child: TextFormField(
        controller: _commentController,
        maxLines: 5,
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 14.h,
          ),
          hintText: 'Please describe your issue in detail...',
          hintStyle: AppTextStyles.title2.copyWith(
            color: AppColors.TextFieldHintColor,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildRadioOption({required String title, required int index}) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF4C6FFF).withValues(alpha: 0.07)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          children: [
            Container(
              width: 18.sp,
              height: 18.sp,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColors.stepperTextColor
                      : const Color(0xFF8B8E97).withValues(alpha: 0.60),
                  width: isSelected ? 6.sp : 2.sp,
                ),
              ),
            ),
            SizedBox(width: 11.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'DMSans',
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF0B0B0F),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomButton(BuildContext context) {
    return BlocBuilder<ReportBloc, ReportState>(
      builder: (context, state) {
        final isLoading = state.status == ReportStatus.loading;
        return Container(
          padding: EdgeInsets.all(16.w),
          decoration: const BoxDecoration(
            color: AppColors.whiteColor,
            border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
          ),
          child: SizedBox(
            width: double.infinity,
            height: 52.h,
            child: ElevatedButton(
              onPressed: isLoading ? null : () => _submit(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.reportColor,
                // disabledBackgroundColor: const Color(
                //   0xFFC24E39,
                // ).withOpacity(0.6),
                foregroundColor: AppColors.whiteColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: isLoading
                  ? const _ThreeDotsLoading()
                  : Text(
                      'Submit Report',
                      style: AppTextStyles.buttonText.copyWith(
                        color: AppColors.whiteColor,
                        fontSize: 15.sp,
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}

// ─── Animated 3-dot loading ───────────────────────────────────────────────────

class _ThreeDotsLoading extends StatefulWidget {
  const _ThreeDotsLoading();

  @override
  State<_ThreeDotsLoading> createState() => _ThreeDotsLoadingState();
}

class _ThreeDotsLoadingState extends State<_ThreeDotsLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (_, __) {
            final offset = (_controller.value + i / 3) % 1.0;
            final dy = offset < 0.5 ? -offset * 3 : -(1 - offset) * 3;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              transform: Matrix4.translationValues(0, dy * 4, 0),
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            );
          },
        );
      }),
    );
  }
}
