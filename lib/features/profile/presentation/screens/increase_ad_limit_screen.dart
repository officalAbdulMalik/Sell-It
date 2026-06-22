import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class IncreaseAdLimitScreen extends StatelessWidget {
  const IncreaseAdLimitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: AppBar(
        backgroundColor: AppColors.whiteColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.titleTextColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Increase Ad Limit',
          style: AppTextStyles.profileTitle.copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.titleTextColor,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _AdUsageCard(),
              SizedBox(height: 16.h),
              _ExtraAdPackCard(),
              SizedBox(height: 12.h),
              _DiscountBanner(),
              SizedBox(height: 24.h),
              _WhyUpgradeSection(),
              SizedBox(height: 24.h),
              _AboutAdLimitsBox(),
              SizedBox(height: 24.h),
              _ChecklistSection(),
              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              offset: const Offset(0, -4),
              blurRadius: 10,
            ),
          ],
        ),
        child: SafeArea(
          child: ButtonComponent(
            text: 'Buy 10 More Ads - Rs 1000',
            backgroundColor: AppColors.stepperTextColor,
            textColor: Colors.white,
            showIconLeft: false,
            showIcon: false,
            onPressed: () {
              _showPaymentSuccessDialog(context);
            },
          ),
        ),
      ),
    );
  }

  void _showPaymentSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
          ),
          backgroundColor: AppColors.whiteColor,
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Decorative Success Icon
                SizedBox(
                  width: 100.w,
                  height: 100.w,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Light green halo
                      Container(
                        width: 80.w,
                        height: 80.w,
                        decoration: BoxDecoration(
                          color: const Color(0xFF22C55E).withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                      ),
                      // Dark green circle
                      Container(
                        width: 56.w,
                        height: 56.w,
                        decoration: const BoxDecoration(
                          color: Color(0xFF22C55E),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 32.sp,
                        ),
                      ),
                      // Decorative dots
                      Positioned(
                        top: 10.w,
                        left: 15.w,
                        child: _buildDot(const Color(0xFFF97316), 6.w),
                      ),
                      Positioned(
                        top: 20.w,
                        right: 15.w,
                        child: _buildDot(const Color(0xFF3B82F6), 5.w),
                      ),
                      Positioned(
                        bottom: 25.w,
                        left: 10.w,
                        child: _buildDot(const Color(0xFFA855F7), 5.w),
                      ),
                      Positioned(
                        bottom: 10.w,
                        right: 20.w,
                        child: _buildDot(const Color(0xFFF59E0B), 7.w),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Ad limit increased!',
                  style: AppTextStyles.profileTitle.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                Text(
                  'Your payment was successful and 10 ads have been added to your account.',
                  style: AppTextStyles.profileSubtitle.copyWith(
                    fontSize: 14.sp,
                    color: AppColors.subtitleTextColor,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 24.h),
                ButtonComponent(
                  text: 'Create Ad',
                  backgroundColor: AppColors.stepperTextColor,
                  textColor: Colors.white,
                  showIconLeft: false,
                  showIcon: false,
                  onPressed: () {
                    Navigator.pop(context); // Close dialog
                  },
                ),
                SizedBox(height: 12.h),
                ButtonComponent(
                  text: 'Home',
                  backgroundColor: const Color(0xFFDBEAFE),
                  textColor: AppColors.stepperTextColor,
                  showIconLeft: false,
                  showIcon: false,
                  onPressed: () {
                    Navigator.pop(context); // Close dialog
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPaymentFailedDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
          ),
          backgroundColor: AppColors.whiteColor,
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Decorative Failed Icon
                SizedBox(
                  width: 100.w,
                  height: 100.w,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Light red halo
                      Container(
                        width: 80.w,
                        height: 80.w,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444).withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                      ),
                      // Dark red circle
                      Container(
                        width: 56.w,
                        height: 56.w,
                        decoration: const BoxDecoration(
                          color: Color(0xFFEF4444),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 32.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Payment failed',
                  style: AppTextStyles.profileTitle.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                Text(
                  'We couldn\'t process your payment. No charge was made — please try again or use a different method.',
                  style: AppTextStyles.profileSubtitle.copyWith(
                    fontSize: 14.sp,
                    color: AppColors.subtitleTextColor,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Error code',
                        style: AppTextStyles.profileSubtitle.copyWith(
                          fontSize: 12.sp,
                          color: AppColors.subtitleTextColor,
                        ),
                      ),
                      Text(
                        'PAY_DECLINED_402',
                        style: AppTextStyles.profileTitle.copyWith(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Courier',
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),
                ButtonComponent(
                  text: 'Retry Payment',
                  backgroundColor: AppColors.stepperTextColor,
                  textColor: Colors.white,
                  showIconLeft: false,
                  showIcon: false,
                  onPressed: () {
                    Navigator.pop(context); // Close dialog
                  },
                ),
                SizedBox(height: 12.h),
                ButtonComponent(
                  text: 'Contact Support',
                  backgroundColor: const Color(0xFFDBEAFE),
                  textColor: AppColors.stepperTextColor,
                  showIconLeft: false,
                  showIcon: false,
                  onPressed: () {
                    Navigator.pop(context); // Close dialog
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDot(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _AdUsageCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderOutlineColor),
        boxShadow: [
          BoxShadow(
            color: AppColors.blackColor.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your ad usage',
                style: AppTextStyles.profileSubtitle.copyWith(
                  fontSize: 14.sp,
                  color: AppColors.subtitleTextColor,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.redColor1.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6.w,
                      height: 6.w,
                      decoration: const BoxDecoration(
                        color: AppColors.redColor1,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'Limit reached',
                      style: AppTextStyles.profileSubtitle.copyWith(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.redColor1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '10',
                style: AppTextStyles.profileTitle.copyWith(
                  fontSize: 32.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                ' / 10 ads used',
                style: AppTextStyles.profileSubtitle.copyWith(
                  fontSize: 14.sp,
                  color: AppColors.subtitleTextColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            '0 ads remaining',
            style: AppTextStyles.profileSubtitle.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.redColor1,
            ),
          ),
          SizedBox(height: 16.h),
          Container(
            height: 8.h,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4.r),
              gradient: const LinearGradient(
                colors: [Color(0xFFF97316), AppColors.redColor1],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExtraAdPackCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.stepperTextColor.withValues(alpha: 0.5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.stepperTextColor.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Extra Ad Pack',
                style: AppTextStyles.profileTitle.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(width: 4.w),
              Icon(
                Icons.bolt,
                color: AppColors.stepperTextColor,
                size: 18.sp,
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            'Add 10 more ads to your account',
            style: AppTextStyles.profileSubtitle.copyWith(
              fontSize: 12.sp,
              color: AppColors.subtitleTextColor,
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Text(
                'Rs 1,000',
                style: AppTextStyles.profileTitle.copyWith(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.liveColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Text(
                  'One-time',
                  style: AppTextStyles.profileSubtitle.copyWith(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.liveColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            'Lifetime validity · no recurring charges',
            style: AppTextStyles.profileSubtitle.copyWith(
              fontSize: 12.sp,
              color: AppColors.subtitleTextColor,
            ),
          ),
          SizedBox(height: 16.h),
          Divider(color: AppColors.borderOutlineColor),
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCheckItem('+10 Additional Ads'),
                    SizedBox(height: 8.h),
                    _buildCheckItem('No expiry — use anytime'),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCheckItem('Instant activation'),
                    SizedBox(height: 8.h),
                    _buildCheckItem('Priority listing eligibility'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCheckItem(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.check,
          color: AppColors.liveColor,
          size: 14.sp,
        ),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.profileTitle.copyWith(
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _DiscountBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF9C3), // Pale yellow
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.sell_outlined,
            color: const Color(0xFFCA8A04), // Dark yellow
            size: 20.sp,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Only Rs 100 per additional ad',
                  style: AppTextStyles.profileTitle.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Transparent flat pricing — no surprises',
                  style: AppTextStyles.profileSubtitle.copyWith(
                    fontSize: 11.sp,
                    color: const Color(0xFFA16207),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WhyUpgradeSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Why upgrade',
          style: AppTextStyles.profileTitle.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 12.h),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12.h,
          crossAxisSpacing: 12.w,
          childAspectRatio: 1.25,
          children: [
            _buildGridItem(
              icon: Icons.wb_sunny_outlined,
              iconColor: const Color(0xFFEA580C),
              bgColor: const Color(0xFFFFEDD5),
              title: 'Reach more buyers',
              subtitle: 'Get in front of more shoppers',
            ),
            _buildGridItem(
              icon: Icons.trending_up,
              iconColor: const Color(0xFF2563EB),
              bgColor: const Color(0xFFDBEAFE),
              title: 'Grow your presence',
              subtitle: 'Build a bigger store front',
            ),
            _buildGridItem(
              icon: Icons.people_outline,
              iconColor: const Color(0xFF16A34A),
              bgColor: const Color(0xFFDCFCE7),
              title: 'More sales chances',
              subtitle: 'Every listing is an opportunity',
            ),
            _buildGridItem(
              icon: Icons.arrow_upward,
              iconColor: const Color(0xFF9333EA),
              bgColor: const Color(0xFFF3E8FF),
              title: 'No waiting limits',
              subtitle: 'Post instantly, anytime',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGridItem({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.borderOutlineColor),
        boxShadow: [
          BoxShadow(
            color: AppColors.blackColor.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 16.sp,
            ),
          ),
          const Spacer(),
          Text(
            title,
            style: AppTextStyles.profileTitle.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            subtitle,
            style: AppTextStyles.profileSubtitle.copyWith(
              fontSize: 10.sp,
              color: AppColors.subtitleTextColor,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutAdLimitsBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFE0E7FF), // Pale indigo
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: const Color(0xFF4F46E5), // Indigo
                size: 18.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                'About ad limits',
                style: AppTextStyles.profileTitle.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF3730A3),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            'Ad limits keep the marketplace fair and listings high-quality. Upgrading lets active sellers list more without waiting — your extra ads activate instantly after payment and never expire.',
            style: AppTextStyles.profileSubtitle.copyWith(
              fontSize: 12.sp,
              color: const Color(0xFF4338CA),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderOutlineColor),
      ),
      child: Column(
        children: [
          _buildListItem(Icons.lock_outline, 'Secure payment'),
          Divider(color: AppColors.borderOutlineColor, height: 24.h),
          _buildListItem(Icons.sync, 'Instant activation'),
          Divider(color: AppColors.borderOutlineColor, height: 24.h),
          _buildListItem(Icons.block, 'No hidden charges'),
          Divider(color: AppColors.borderOutlineColor, height: 24.h),
          _buildListItem(Icons.verified_outlined, 'Verified marketplace'),
        ],
      ),
    );
  }

  Widget _buildListItem(IconData icon, String title) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.stepperTextColor,
          size: 18.sp,
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.profileTitle.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Icon(
          Icons.check,
          color: AppColors.stepperTextColor,
          size: 16.sp,
        ),
      ],
    );
  }
}
