import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_step_app_bar.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/leave_ad_creation_dialog.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_bottom_button.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_image_carousel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ReviewDetailsScreen extends StatelessWidget {
  const ReviewDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: const CustomStepAppBar(
        title: 'Review Details',
        currentStep: 3,
        totalSteps: 4,
      ),
      body: Stack(
        children: [
          // Scrollable Content
          SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 120.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ReviewImageCarousel(),
                SizedBox(height: 16.h),

                // TITLE Card
                _ReviewCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionLabel('TITLE'),
                      SizedBox(height: 4.h),
                      Text(
                        'Sony WH-1000XM5 Wireless\nHeadphones',
                        style: AppTextStyles.title.copyWith(fontSize: 16.sp),
                      ),
                    ],
                  ),
                ),

                // PRICE and CONDITION Cards
                Row(
                  children: [
                    Expanded(
                      child: _ReviewCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _SectionLabel('PRICE'),
                            SizedBox(height: 4.h),
                            Text(
                              'Rs 249',
                              style: AppTextStyles.title.copyWith(
                                fontSize: 20.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: _ReviewCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _SectionLabel('CONDITION'),
                            SizedBox(height: 8.h),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.stepperTextColor.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Text(
                                'New',
                                style: AppTextStyles.buttonText2.copyWith(
                                  color: AppColors.stepperTextColor,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // CATEGORY Card
                _ReviewCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionLabel('CATEGORY'),
                      SizedBox(height: 4.h),
                      Text(
                        'Electronics > Audio',
                        style: AppTextStyles.description1.copyWith(
                          color: AppColors.titleTextColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                // DESCRIPTION Card
                _ReviewCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionLabel('DESCRIPTION'),
                      SizedBox(height: 4.h),
                      Text(
                        'Selling my personal MacBook Pro 16" with M3 Pro chip — purchased directly from Apple in December 2023. My daily driver for video editing and software development, performing flawlessly.',
                        style: AppTextStyles.description1.copyWith(
                          color: AppColors.titleTextColor,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                // LOCATION Card
                _ReviewCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionLabel('LOCATION'),
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Image.asset(
                            AppImages.location1,
                            height: 13.h,
                            width: 11.w,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            'San Francisco, CA',
                            style: AppTextStyles.description1.copyWith(
                              color: AppColors.titleTextColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // DETAILS Card
                _ReviewCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionLabel('DETAILS'),
                      SizedBox(height: 12.h),
                      _ReviewDetailRow(label: 'Brand', value: 'Apple'),
                      _ReviewDetailRow(
                        label: 'Model',
                        value: 'MacBook Pro 16"',
                      ),
                      _ReviewDetailRow(label: 'Year', value: '2023'),
                      _ReviewDetailRow(
                        label: 'Processor',
                        value: 'M3 Pro (12-core)',
                      ),
                      _ReviewDetailRow(label: 'Memory', value: '18GB Unified'),
                      _ReviewDetailRow(label: 'Storage', value: '512GB SSD'),
                      _ReviewDetailRow(
                        label: 'Feature',
                        value: 'Detail',
                        isChecked: true,
                      ),
                      SizedBox(height: 8.h),
                      const Divider(color: AppColors.ScrollColor, height: 1),
                      SizedBox(height: 12.h),
                      Center(
                        child: TextButton.icon(
                          onPressed: () {},
                          icon: Icon(
                            Icons.add,
                            color: AppColors.stepperTextColor,
                            size: 16.sp,
                          ),
                          label: Text(
                            'Add new field',
                            style: AppTextStyles.buttonText2.copyWith(
                              color: AppColors.stepperTextColor,
                              fontSize: 14.sp,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Fixed Bottom Button
          ReviewBottomButton(
            label: 'Preview Listing',
            onPressed: () {
              print('Preview Listing--------------------->');
              showDialog(
                context: context,
                builder: (context) => const LeaveAdCreationDialog(),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ── Private helper widgets (screen-local, no separate file needed) ────────────

class _ReviewCard extends StatelessWidget {
  final Widget child;

  const _ReviewCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: child,
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.description1.copyWith(
        fontSize: 10.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.TextFieldHintColor,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _ReviewDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isChecked;

  const _ReviewDetailRow({
    required this.label,
    required this.value,
    this.isChecked = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.description1.copyWith(
                color: AppColors.titleTextColor,
                fontWeight: FontWeight.w600,
                fontSize: 13.sp,
              ),
            ),
          ),
          Text(
            value,
            style: AppTextStyles.description1.copyWith(
              color: AppColors.stepperTextColor,
              fontWeight: FontWeight.w500,
              fontSize: 13.sp,
            ),
          ),
          SizedBox(width: 8.w),
          if (isChecked)
            Container(
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: AppColors.stepperTextColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Image.asset(AppImages.checked, height: 15.h, width: 15.w),
            )
          else
            Image.asset(AppImages.delete, height: 15.h, width: 15.w),
        ],
      ),
    );
  }
}
