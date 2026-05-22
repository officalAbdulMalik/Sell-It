import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_step_app_bar.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/leave_ad_creation_dialog.dart';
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
                // Image Carousel
                SizedBox(
                  height: 120.h,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: 3,
                    itemBuilder: (context, index) {
                      return Container(
                        width: 120.w,
                        margin: EdgeInsets.only(right: 12.w),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.r),
                          image: const DecorationImage(
                            image: AssetImage(AppImages.gradientCar),
                            fit: BoxFit.cover,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 16.h),

                // TITLE Card
                _buildCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionLabel('TITLE'),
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
                      child: _buildCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionLabel('PRICE'),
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
                      child: _buildCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionLabel('CONDITION'),
                            SizedBox(height: 8.h),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryColor.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Text(
                                'New',
                                style: AppTextStyles.buttonText2.copyWith(
                                  color: AppColors.primaryColor,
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
                _buildCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionLabel('CATEGORY'),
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
                _buildCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionLabel('DESCRIPTION'),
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
                _buildCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionLabel('LOCATION'),
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: AppColors.primaryColor,
                            size: 16.sp,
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
                _buildCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionLabel('DETAILS'),
                      SizedBox(height: 12.h),
                      _buildDetailRow('Brand', 'Apple'),
                      _buildDetailRow('Model', 'MacBook Pro 16"'),
                      _buildDetailRow('Year', '2023'),
                      _buildDetailRow('Processor', 'M3 Pro (12-core)'),
                      _buildDetailRow('Memory', '18GB Unified'),
                      _buildDetailRow('Storage', '512GB SSD'),
                      _buildDetailRow('Feature', 'Detail', isChecked: true),
                      SizedBox(height: 8.h),
                      const Divider(color: AppColors.ScrollColor, height: 1),
                      SizedBox(height: 12.h),
                      Center(
                        child: TextButton.icon(
                          onPressed: () {},
                          icon: Icon(
                            Icons.add,
                            color: AppColors.primaryColor,
                            size: 16.sp,
                          ),
                          label: Text(
                            'Add new field',
                            style: AppTextStyles.buttonText2.copyWith(
                              color: AppColors.primaryColor,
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
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 32.h),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    AppColors.bgColor,
                    AppColors.bgColor.withValues(alpha: 0.9),
                    AppColors.bgColor.withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 0.7, 1.0],
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 50.h,
                child: ElevatedButton(
                  onPressed: () {
                    print('Preview Listing--------------------->');
                    showDialog(
                      context: context,
                      builder: (context) => const LeaveAdCreationDialog(),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Preview Listing',
                    style: AppTextStyles.buttonText.copyWith(
                      color: AppColors.whiteColor,
                      fontSize: 16.sp,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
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

  Widget _buildSectionLabel(String text) {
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

  Widget _buildDetailRow(String label, String value, {bool isChecked = false}) {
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
              color: AppColors.primaryColor,
              fontWeight: FontWeight.w500,
              fontSize: 13.sp,
            ),
          ),
          SizedBox(width: 8.w),
          if (isChecked)
            Container(
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check,
                color: AppColors.primaryColor,
                size: 12.sp,
              ),
            )
          else
            Icon(Icons.delete_outline, color: AppColors.redColor, size: 16.sp),
        ],
      ),
    );
  }
}
