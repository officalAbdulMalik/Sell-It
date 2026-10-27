import 'package:cell_it/features/profile/data/repository/profile_repository.dart';
import 'package:cell_it/features/profile/presentation/widgets/tablet/tablet_right_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class TabletFeedbackCard extends StatefulWidget {
  const TabletFeedbackCard({super.key});

  @override
  State<TabletFeedbackCard> createState() => _TabletFeedbackCardState();
}

class _TabletFeedbackCardState extends State<TabletFeedbackCard> {
  final TextEditingController _feedbackController = TextEditingController();
  final int _feedbackRating = 5;
  bool _isSubmittingFeedback = false;

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _submitFeedback() async {
    if (_feedbackController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.enterYourFeedback),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }
    setState(() => _isSubmittingFeedback = true);
    try {
      await ProfileRepository().submitAppReview(
        _feedbackRating == 0 ? 5 : _feedbackRating,
        _feedbackController.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _isSubmittingFeedback = false;
        _feedbackController.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.feedbackThanks),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmittingFeedback = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.failedToSubmitFeedback('$e')),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TabletRightHeader(
          title: context.l10n.helpUsImprove,
          subtitle: context.l10n.feedbackSubtitleTablet,
        ),
        SizedBox(height: 16.sp),
        const Divider(height: 1, color: Color(0xFFF1F5F9)),
        SizedBox(height: 20.sp),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: TextField(
            controller: _feedbackController,
            maxLines: 7,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 14.sp,
              color: const Color(0xFF1E293B),
            ),
            decoration: InputDecoration(
              hintText: context.l10n.shareExperienceHint,
              hintStyle: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 14.sp,
                color: const Color(0xFFCBD5E1),
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16.sp),
            ),
          ),
        ),
        SizedBox(height: 24.sp),
        Center(
          child: SizedBox(
            width: 250.sp,
            height: 48.sp,
            child: ElevatedButton(
              onPressed: _isSubmittingFeedback ? null : _submitFeedback,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4C6FFF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
                elevation: 0,
              ),
              child: _isSubmittingFeedback
                  ? SizedBox(
                      height: 20.sp,
                      width: 20.sp,
                      child: const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      context.l10n.submit,
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        color: Colors.white,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
