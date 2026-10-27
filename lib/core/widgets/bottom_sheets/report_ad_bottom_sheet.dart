import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/report/data/repository/report_repository.dart';
import 'package:cell_it/features/report/presentation/bloc/report_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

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
  String? _errorMessage;
  String? _successMessage;

  static const List<String> _reasons = [
    'Misleading or inaccurate photos',
    'Wrong price listed',
    'Item already sold',
    'Spam or duplicate listing',
    'Prohibited or illegal item',
    'Possible scam',
    'Other',
  ];

  // Shown in place of [_reasons], which stay English for the API.
  List<String> get _reasonLabels => [
    context.l10n.reasonMisleadingPhotos,
    context.l10n.reasonWrongPrice,
    context.l10n.reasonAlreadySold,
    context.l10n.reasonSpamDuplicate,
    context.l10n.reasonProhibited,
    context.l10n.reportPossibleScam,
    context.l10n.reportOther,
  ];

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _showInlineBanner(String message, {bool isError = true}) {
    setState(() {
      if (isError) {
        _errorMessage = message;
        _successMessage = null;
      } else {
        _successMessage = message;
        _errorMessage = null;
      }
    });
    // Auto-dismiss after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _errorMessage = null;
          _successMessage = null;
        });
      }
    });
  }

  void _submit(BuildContext context) {
    if (_commentController.text.trim().isEmpty) {
      _showInlineBanner(context.l10n.pleaseEnterMessage, isError: true);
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
          _showInlineBanner(context.l10n.reportSubmitted, isError: false);
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) Navigator.of(context).pop();
          });
        } else if (state.status == ReportStatus.failure) {
          _showInlineBanner(
            state.errorMessage ?? context.l10n.somethingWentWrong,
            isError: true,
          );
        }
      },
      child: Container(
        width: double.infinity,
        height: MediaQuery.of(context).size.height - 152.sp,
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 5.sp),
            Center(
              child: Container(
                height: 3.sp,
                width: 36.sp,
                decoration: BoxDecoration(
                  color: AppColors.ScrollColor,
                  borderRadius: BorderRadius.circular(100.r),
                ),
              ),
            ),
            _buildHeader(context),
            // ── Inline validation / success banner ──────────────────────────
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              child: (_errorMessage != null || _successMessage != null)
                  ? Container(
                      width: double.infinity,
                      margin: EdgeInsets.symmetric(
                        horizontal: 16.sp,
                        vertical: 4.sp,
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.sp,
                        vertical: 10.sp,
                      ),
                      decoration: BoxDecoration(
                        color: _errorMessage != null
                            ? AppColors.reportColor.withValues(alpha: 0.1)
                            : const Color(0xFF22C55E).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(
                          color: _errorMessage != null
                              ? AppColors.reportColor.withValues(alpha: 0.4)
                              : const Color(0xFF22C55E).withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _errorMessage != null
                                ? Icons.error_outline_rounded
                                : Icons.check_circle_outline_rounded,
                            color: _errorMessage != null
                                ? AppColors.reportColor
                                : const Color(0xFF22C55E),
                            size: 18.sp,
                          ),
                          SizedBox(width: 8.sp),
                          Expanded(
                            child: Text(
                              _errorMessage ?? _successMessage ?? '',
                              style: AppTextStyles.bodyMedium19.copyWith(
                                fontSize: 12.sp,
                                color: _errorMessage != null
                                    ? AppColors.reportColor
                                    : const Color(0xFF22C55E),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => setState(() {
                              _errorMessage = null;
                              _successMessage = null;
                            }),
                            child: Icon(
                              Icons.close_rounded,
                              size: 16.sp,
                              color: _errorMessage != null
                                  ? AppColors.reportColor
                                  : const Color(0xFF22C55E),
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: 24.sp,
                  vertical: 20.sp,
                ),
                children: [
                  Text(
                    context.l10n.messageLabel,
                    style: AppTextStyles.title2.copyWith(
                      fontWeight: FontWeight.w400,
                      color: AppColors.color1E1E1E,
                    ),
                  ),
                  SizedBox(height: 8.sp),
                  _buildTextField(),
                  SizedBox(height: 10.sp),
                  ..._reasons.asMap().entries.map(
                    (e) => _buildRadioOption(
                      title: _reasonLabels[e.key],
                      index: e.key,
                    ),
                  ),
                  SizedBox(height: 40.sp),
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
      padding: EdgeInsets.fromLTRB(16.sp, 11.sp, 24.sp, 12.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Image.asset(
                  AppImages.arrowleft,
                  matchTextDirection: true,
                  width: 24.sp,
                  height: 24.sp,
                ),
              ),
              SizedBox(width: 9.sp),
              Text(context.l10n.reportThisAd, style: AppTextStyles.headerText),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextField() {
    return Stack(
      children: [
        Container(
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
                horizontal: 16.sp,
                vertical: 14.sp,
              ),
              hintText: context.l10n.issueDetailHint,
              hintStyle: AppTextStyles.title2.copyWith(
                color: AppColors.TextFieldHintColor,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 6.sp,
          right: 6.sp,
          child: Image.asset(AppImages.drag, width: 7.sp, height: 7.sp),
        ),
      ],
    );
  }

  Widget _buildRadioOption({required String title, required int index}) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: Container(
        margin: EdgeInsets.only(bottom: 8.sp),
        padding: EdgeInsets.symmetric(horizontal: 24.sp, vertical: 12.sp),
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
            SizedBox(width: 11.sp),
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
          padding: EdgeInsets.all(16.sp),
          decoration: const BoxDecoration(
            color: AppColors.whiteColor,
            border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
          ),
          child: SizedBox(
            width: double.infinity,
            height: 52.sp,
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
                      context.l10n.submitReport,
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
