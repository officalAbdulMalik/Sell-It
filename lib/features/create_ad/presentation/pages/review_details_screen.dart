import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_step_app_bar.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/leave_ad_creation_dialog.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_bottom_button.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_image_carousel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ReviewDetailsScreen extends StatelessWidget {
  final AnalyzeVideoResponseModel data;
  final String videoPath;

  const ReviewDetailsScreen({
    super.key,
    required this.data,
    required this.videoPath,
  });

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
                ReviewImageCarousel(images: data.extractedImages),
                SizedBox(height: 16.h),

                // TITLE Card
                _ReviewCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionLabel('TITLE'),
                      SizedBox(height: 4.h),
                      Text(
                        data.suggestedTitle.isNotEmpty
                            ? data.suggestedTitle
                            : 'No Title',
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
                              'Rs ${data.estimatedMarketPrice}',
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
                                data.detectedCondition.isNotEmpty
                                    ? data.detectedCondition
                                    : 'Unknown',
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
                        data.category.isNotEmpty
                            ? data.category
                            : 'No Category',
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
                        data.description.isNotEmpty
                            ? data.description
                            : 'No Description',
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
                      _ReviewDetailRow(
                        label: 'Brand',
                        value: data.brand.isNotEmpty ? data.brand : '-',
                      ),
                      _ReviewDetailRow(
                        label: 'Model',
                        value: data.model.isNotEmpty ? data.model : '-',
                      ),
                      _ReviewDetailRow(
                        label: 'Year',
                        value: data.year.isNotEmpty ? data.year : '-',
                      ),
                      _ReviewDetailRow(
                        label: 'Processor',
                        value: data.processor.isNotEmpty ? data.processor : '-',
                      ),
                      _ReviewDetailRow(
                        label: 'Memory',
                        value: data.memory.isNotEmpty ? data.memory : '-',
                      ),
                      _ReviewDetailRow(
                        label: 'Storage',
                        value: data.storage.isNotEmpty ? data.storage : '-',
                      ),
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
                builder: (context) =>
                    LeaveAdCreationDialog(data: data, videoPath: videoPath),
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
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 16.h),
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
                  child: Image.asset(
                    AppImages.checked,
                    height: 15.h,
                    width: 15.w,
                  ),
                )
              else
                Image.asset(AppImages.delete, height: 15.h, width: 15.w),
            ],
          ),
        ),
        Divider(
          color: Colors.grey.withValues(alpha: 0.2),
          height: 1,
          thickness: 1,
        ),
      ],
    );
  }
}
