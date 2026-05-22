import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_step_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdPreviewScreen extends StatefulWidget {
  const AdPreviewScreen({super.key});

  @override
  State<AdPreviewScreen> createState() => _AdPreviewScreenState();
}

class _AdPreviewScreenState extends State<AdPreviewScreen> {
  bool _isExpanded = false;
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: const CustomStepAppBar(title: '', currentStep: 4, totalSteps: 4),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 100.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Video Player Placeholder
                Container(
                  width: double.infinity,
                  height: 200.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    image: const DecorationImage(
                      image: AssetImage(AppImages.gradientCar),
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
                              child: Stack(
                                alignment: Alignment.centerLeft,
                                children: [
                                  LinearProgressIndicator(
                                    value: 0.25,
                                    backgroundColor: AppColors.whiteColor
                                        .withValues(alpha: 0.3),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                          AppColors.whiteColor,
                                        ),
                                    minHeight: 2.h,
                                  ),
                                  Positioned(
                                    left: 40.w, // Position the thumb
                                    child: Container(
                                      width: 8.w,
                                      height: 8.w,
                                      decoration: const BoxDecoration(
                                        color: AppColors.whiteColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                ],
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
                SizedBox(height: 16.h),

                // Price and Info Card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Rs 2,499',
                            style: AppTextStyles.title.copyWith(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Text(
                              'USED',
                              style: AppTextStyles.buttonText2.copyWith(
                                color: AppColors.whiteColor,
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Apple MacBook Pro 16" M3 Pro',
                        style: AppTextStyles.title.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            color: AppColors.primaryColor,
                            size: 14.sp,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            'Peshawar, Pakistan',
                            style: AppTextStyles.description1.copyWith(
                              fontSize: 12.sp,
                              color: AppColors.TextFieldHintColor,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            color: AppColors.primaryColor,
                            size: 16.sp,
                          ),
                          const Spacer(),
                          Text(
                            '25 days ago',
                            style: AppTextStyles.description1.copyWith(
                              fontSize: 12.sp,
                              color: AppColors.TextFieldHintColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),

                // Tabs
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    children: [
                      _buildTabItem('Overview', 0),
                      SizedBox(width: 24.w),
                      _buildTabItem('Details', 1),
                      SizedBox(width: 24.w),
                      _buildTabItem('Photos', 2),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),

                // Tab Content
                if (_selectedTabIndex == 0) _buildOverviewTab(),
                if (_selectedTabIndex == 1) _buildDetailsTab(),
                if (_selectedTabIndex == 2) _buildPhotosTab(),
              ],
            ),
          ),

          // Fixed Publish Button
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
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Publish',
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

  Widget _buildTabItem(String title, int index) {
    final isActive = _selectedTabIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTabIndex = index;
        });
      },
      child: Column(
        children: [
          Text(
            title,
            style: AppTextStyles.buttonText2.copyWith(
              color: isActive
                  ? AppColors.primaryColor
                  : AppColors.titleTextColor,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
          SizedBox(height: 8.h),
          if (isActive)
            Container(height: 2.h, width: 40.w, color: AppColors.primaryColor)
          else
            Container(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Description',
            style: AppTextStyles.title.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            'Selling my personal MacBook Pro 16" with M3 Pro chip — purchased directly from Apple in December 2023. My daily driver for video editing and software development, performing flawlessly. The laptop has been kept in a pristine condition with no scratches or dents. It comes with the original charger and original packaging.',
            maxLines: _isExpanded ? null : 2,
            overflow: _isExpanded ? null : TextOverflow.ellipsis,
            style: AppTextStyles.description1.copyWith(
              color: AppColors.TextFieldHintColor,
              height: 1.5,
            ),
          ),
          SizedBox(height: 8.h),
          GestureDetector(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _isExpanded ? 'Show less' : 'Read more',
                  style: AppTextStyles.description1.copyWith(
                    color: AppColors.primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Icon(
                  _isExpanded ? Icons.expand_less : Icons.chevron_right,
                  color: AppColors.primaryColor,
                  size: 16.sp,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsTab() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow('Brand', 'Apple'),
          const Divider(color: AppColors.ScrollColor, height: 1),
          _buildDetailRow('Model', 'MacBook Pro 16"'),
          const Divider(color: AppColors.ScrollColor, height: 1),
          _buildDetailRow('Year', '2023'),
          const Divider(color: AppColors.ScrollColor, height: 1),
          _buildDetailRow('Processor', 'M3 Pro (12-core)'),
          const Divider(color: AppColors.ScrollColor, height: 1),
          _buildDetailRow('Memory', '18GB Unified'),
          const Divider(color: AppColors.ScrollColor, height: 1),
          _buildDetailRow('Storage', '512GB SSD'),
          const Divider(color: AppColors.ScrollColor, height: 1),
          _buildDetailRow('Retail Price', '\$3,499 new'),
          SizedBox(height: 12.h),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Show all 12 fields',
                  style: AppTextStyles.buttonText2.copyWith(
                    color: AppColors.primaryColor,
                    fontSize: 12.sp,
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.primaryColor,
                  size: 16.sp,
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.description1.copyWith(
              color: AppColors.titleTextColor,
              fontWeight: FontWeight.w600,
              fontSize: 12.sp,
            ),
          ),
          Text(
            value,
            style: AppTextStyles.description1.copyWith(
              color: AppColors.primaryColor,
              fontWeight: FontWeight.w500,
              fontSize: 12.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotosTab() {
    return Column(
      children: [
        // Main Image
        Container(
          width: double.infinity,
          height: 200.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            image: const DecorationImage(
              image: AssetImage(AppImages.gradientCar),
              fit: BoxFit.cover,
            ),
          ),
        ),
        SizedBox(height: 12.h),
        // Grid of smaller images
        GridView.count(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 12.h,
          childAspectRatio: 1.2,
          children: List.generate(
            4,
            (index) => Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                image: const DecorationImage(
                  image: AssetImage(AppImages.gradientCar),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
