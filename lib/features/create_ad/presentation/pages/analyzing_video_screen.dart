import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_step_app_bar.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/extraction_status_item.dart';
import 'package:cell_it/features/create_ad/presentation/pages/review_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AnalyzingVideoScreen extends StatelessWidget {
  const AnalyzingVideoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: const CustomStepAppBar(
        title: 'Analyzing Video',
        currentStep: 2,
        totalSteps: 4,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            children: [
              // Video Player Placeholder
              Container(
                width: double.infinity,
                height: 200.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  image: const DecorationImage(
                    image: AssetImage(AppImages.banner),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Stack(
                  children: [
                    // Play icon
                    Center(
                      child: Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.blackColor.withValues(alpha: 0.4),
                        ),
                        child: Icon(
                          Icons.play_arrow,
                          color: AppColors.whiteColor,
                          size: 30.sp,
                        ),
                      ),
                    ),
                    // Progress bar and time
                    Positioned(
                      bottom: 12.h,
                      left: 12.w,
                      right: 12.w,
                      child: Row(
                        children: [
                          Icon(
                            Icons.play_arrow,
                            color: AppColors.whiteColor,
                            size: 16.sp,
                          ),
                          SizedBox(width: 4.w),
                          Icon(
                            Icons.volume_up,
                            color: AppColors.whiteColor,
                            size: 16.sp,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            '0:36 / 3:47',
                            style: AppTextStyles.cardText.copyWith(
                              color: AppColors.whiteColor,
                              fontSize: 10.sp,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: LinearProgressIndicator(
                              value: 0.15,
                              backgroundColor: AppColors.whiteColor.withValues(
                                alpha: 0.3,
                              ),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.whiteColor,
                              ),
                              minHeight: 2.h,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Icon(
                            Icons.fullscreen,
                            color: AppColors.whiteColor,
                            size: 16.sp,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.h),

              // AI Extraction Card
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ReviewDetailsScreen(),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.blackColor.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(10.w),
                            decoration: BoxDecoration(
                              color: AppColors.colorWith10Opacity,
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Image.asset(
                              AppImages.ai,
                              height: 36.h,
                              width: 36.w,
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'AI is extracting details',
                                  style: AppTextStyles.labelText.copyWith(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  'About 10 seconds remaining',
                                  style: AppTextStyles.description1.copyWith(
                                    fontSize: 12.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '50%',
                            style: AppTextStyles.buttonText2.copyWith(
                              fontSize: 14.sp,
                              color: AppColors.primaryColor,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      // Global Progress Bar
                      LinearProgressIndicator(
                        value: 0.5,
                        backgroundColor: AppColors.ScrollColor,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primaryColor,
                        ),
                        minHeight: 4.h,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      SizedBox(height: 20.h),
                      const Divider(color: AppColors.ScrollColor, height: 1),
                      SizedBox(height: 16.h),

                      // Status Items
                      const ExtractionStatusItem(
                        title: 'Title',
                        status: ExtractionStatus.done,
                      ),
                      const ExtractionStatusItem(
                        title: 'Category',
                        status: ExtractionStatus.done,
                      ),
                      const ExtractionStatusItem(
                        title: 'Condition',
                        status: ExtractionStatus.working,
                      ),
                      const ExtractionStatusItem(
                        title: 'Price',
                        status: ExtractionStatus.working,
                      ),
                      const ExtractionStatusItem(
                        title: 'Description',
                        status: ExtractionStatus.working,
                      ),
                      const ExtractionStatusItem(
                        title: 'Details',
                        status: ExtractionStatus.working,
                      ),
                      const ExtractionStatusItem(
                        title: 'Photos',
                        status: ExtractionStatus.working,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
