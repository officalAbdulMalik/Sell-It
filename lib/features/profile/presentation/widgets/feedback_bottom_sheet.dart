import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:cell_it/features/profile/data/repository/profile_repository.dart';

class FeedbackBottomSheet extends StatefulWidget {
  const FeedbackBottomSheet({super.key});

  @override
  State<FeedbackBottomSheet> createState() => _FeedbackBottomSheetState();
}

class _FeedbackBottomSheetState extends State<FeedbackBottomSheet> {
  int _rating = 0;
  final TextEditingController _feedbackController = TextEditingController();
  bool _isLoading = false;
  final ProfileRepository _profileRepository = ProfileRepository();

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // We can use Padding to avoid keyboard overlapping if needed
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 16.h),
            // Drag handle
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.borderOutlineColor,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
            SizedBox(height: 24.h),

            // Scrollable Content
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Help Us Improve!',
                      style: AppTextStyles.title2.copyWith(fontSize: 20.sp),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      'Your opinion matters. Share your feedback to\nhelp us improve.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.description.copyWith(
                        fontSize: 12.sp, // Match design subtitle size
                        color: AppColors.blackTextColor,
                      ),
                    ),
                    SizedBox(height: 24.h),

                    // Rating Stars
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (index) {
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _rating = index + 1;
                              });
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4.w),
                              child: Icon(
                                index < _rating
                                    ? Icons.star
                                    : Icons.star_border,
                                size: 40.sp,
                                color: index < _rating
                                    ? Colors.amber
                                    : AppColors.cardLightTextColor,
                              ),
                            ),
                          );
                        }),
                      ),
                    ),

                    SizedBox(height: 24.h),
                    CustomTextField(
                      controller: _feedbackController,
                      hintText: 'Share your experience',
                      maxLines: 5,
                    ),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),

            // Fixed Submit Button
            Padding(
              padding: EdgeInsets.only(left: 24.w, right: 24.w, bottom: 24.h),
              child: ButtonComponent(
                text: 'Submit',
                showIconLeft: false,
                showIcon: false,
                backgroundColor:
                    AppColors.stepperTextColor, // matching confirm button color
                isLoading: _isLoading,
                onPressed: () async {
                  if (_rating == 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please select a rating')),
                    );
                    return;
                  }
                  setState(() {
                    _isLoading = true;
                  });
                  try {
                    await _profileRepository.submitAppReview(
                      _rating,
                      _feedbackController.text,
                    );
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Thank you for your feedback!')),
                      );
                      Navigator.pop(context);
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to submit feedback: $e')),
                      );
                    }
                  } finally {
                    if (mounted) {
                      setState(() {
                        _isLoading = false;
                      });
                    }
                  }
                },
              ),
            ),
            //  SizedBox(height: 10.h),
          ],
        ),
      ),
    );
  }
}
