import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/features/home/presentation/widgets/home_product_card.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PublicProfileScreen extends StatelessWidget {
  const PublicProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        backgroundColor: AppColors.bgColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.titleTextColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Public Profile',
          style: AppTextStyles.profileTitle.copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.titleTextColor,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: InkWell(
              onTap: () {},
              child: Container(
                padding: EdgeInsets.all(8.w),
                decoration: const BoxDecoration(
                  color: AppColors.titleTextColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.ios_share,
                  color: AppColors.whiteColor,
                  size: 18.sp,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              Container(
                margin: EdgeInsets.only(bottom: 16.h),
                child: CircleAvatar(
                  radius: 40.r,
                  backgroundColor: AppColors.ScrollColor,
                  backgroundImage: const AssetImage(AppImages.Avatar),
                ),
              ),

              // User Info Card
              _UserInfoCard(),
              SizedBox(height: 16.h),

              // Performance Card
              _PerformanceCard(),
              SizedBox(height: 16.h),

              // About Card
              _AboutCard(),
              SizedBox(height: 24.h),

              // Published Listing Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Published Listing',
                    style: AppTextStyles.profileTitle.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.titleTextColor,
                    ),
                  ),
                  Text(
                    'See All (127)',
                    style: AppTextStyles.profileSubtitle.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.stepperTextColor,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),

              // Published Listing Grid
              GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12.w,
                  mainAxisSpacing: 12.h,
                  childAspectRatio: 0.62,
                ),
                itemCount: 2,
                itemBuilder: (context, index) {
                  return HomeProductCard(
                    product: HomeProductData(
                      title: 'Mid-Century Lounge Chair',
                      price: 'Rs 1,240',
                      location: 'Austin, TX',
                      timeAgo: '5h ago',
                      tag: index == 0 ? 'NEW' : 'USED',
                      imageUrl: AppImages.appIcon, // Placeholder image
                    ),
                  );
                },
              ),
              SizedBox(height: 24.h),

              // Sold Ads Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Sold Ads',
                    style: AppTextStyles.profileTitle.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.titleTextColor,
                    ),
                  ),
                  Text(
                    'See All (80)',
                    style: AppTextStyles.profileSubtitle.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.stepperTextColor,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),

              // Sold Ads Grid
              GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12.w,
                  mainAxisSpacing: 12.h,
                  childAspectRatio: 0.62,
                ),
                itemCount: 2,
                itemBuilder: (context, index) {
                  return HomeProductCard(
                    product: HomeProductData(
                      title: 'Mid-Century Lounge Chair',
                      price: 'Rs 1,240',
                      location: 'Austin, TX',
                      timeAgo: '5h ago',
                      tag: index == 0 ? 'NEW' : 'USED',
                      imageUrl: AppImages.appIcon, // Placeholder image
                    ),
                  );
                },
              ),
              SizedBox(height: 24.h),

              // Safety Tips
              _SafetyTipsCard(),
              SizedBox(height: 24.h),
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
          child: Row(
            children: [
              Expanded(
                child: ButtonComponent(
                  text: 'Call',
                  backgroundColor: Colors.black,
                  textColor: Colors.white,
                  iconcolor: Colors.white,
                  iconPath: AppImages.phone,
                  showIcon: false,
                  showIconLeft: true,
                  onPressed: () {},
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: ButtonComponent(
                  text: 'Chat',
                  backgroundColor: AppColors.stepperTextColor,
                  textColor: Colors.white,
                  iconcolor: Colors.white,
                  iconPath: AppImages.chats,
                  showIcon: false,
                  showIconLeft: true,
                  onPressed: () {},
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserInfoCard extends StatelessWidget {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Huzaifa Shah',
                style: AppTextStyles.profileTitle.copyWith(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.titleTextColor,
                ),
              ),
              SizedBox(width: 6.w),
              Icon(
                Icons.verified_outlined,
                color: AppColors.stepperTextColor,
                size: 20.sp,
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    color: AppColors.stepperTextColor,
                    size: 16.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Peshawar, Pakistan',
                    style: AppTextStyles.profileSubtitle.copyWith(
                      fontSize: 12.sp,
                      color: AppColors.subtitleTextColor,
                    ),
                  ),
                ],
              ),
              Text(
                'Member since Jan 2022',
                style: AppTextStyles.profileSubtitle.copyWith(
                  fontSize: 12.sp,
                  color: AppColors.subtitleTextColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Container(
                width: 6.w,
                height: 6.w,
                decoration: const BoxDecoration(
                  color: AppColors.liveColor,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 6.w),
              Text(
                'Active 2 hours ago',
                style: AppTextStyles.profileSubtitle.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.liveColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PerformanceCard extends StatelessWidget {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Performance',
            style: AppTextStyles.profileTitle.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.titleTextColor,
            ),
          ),
          SizedBox(height: 16.h),
          _buildPerformanceItem(
            icon: Icons.bolt,
            iconColor: AppColors.stepperTextColor,
            title: 'Avg. Response Time',
            subtitle: 'Under 5 minutes',
          ),
          SizedBox(height: 12.h),
          _buildPerformanceItem(
            icon: Icons.check_circle_outline,
            iconColor: AppColors.liveColor,
            title: 'Response Rate',
            subtitle: '98% of messages',
          ),
          SizedBox(height: 12.h),
          _buildPerformanceItem(
            icon: Icons.sync_alt,
            iconColor: AppColors.intigoColor,
            title: 'Last Responded',
            subtitle: '2 hours ago',
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.bgColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: const BoxDecoration(
              color: AppColors.whiteColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 20.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.profileSubtitle.copyWith(
                  fontSize: 12.sp,
                  color: AppColors.subtitleTextColor,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                subtitle,
                style: AppTextStyles.profileTitle.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.titleTextColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AboutCard extends StatefulWidget {
  @override
  State<_AboutCard> createState() => _AboutCardState();
}

class _AboutCardState extends State<_AboutCard> {
  bool _isExpanded = false;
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About',
            style: AppTextStyles.profileTitle.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.titleTextColor,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            'Selling my personal MacBook Pro 16" with M3 Pro chip — purchased directly from Apple in December 2023. My daily driver for video editing and software development, performing flawlessly.',
            maxLines: _isExpanded ? null : 2,
            overflow: _isExpanded ? null : TextOverflow.ellipsis,
            style: AppTextStyles.profileSubtitle.copyWith(
              fontSize: 14.sp,
              height: 1.5,
              color: AppColors.subtitleTextColor,
            ),
          ),
          SizedBox(height: 8.h),
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _isExpanded ? 'Read less' : 'Read more',
                  style: AppTextStyles.profileTitle.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.stepperTextColor,
                  ),
                ),
                SizedBox(width: 4.w),
                Icon(
                  _isExpanded ? Icons.keyboard_arrow_up : Icons.arrow_forward_ios,
                  color: AppColors.stepperTextColor,
                  size: 14.sp,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SafetyTipsCard extends StatelessWidget {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.shield_outlined,
                color: AppColors.subtitleTextColor,
                size: 16.sp,
              ),
              SizedBox(width: 6.w),
              Text(
                'SAFETY TIPS',
                style: AppTextStyles.profileTitle.copyWith(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.subtitleTextColor,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          _buildBulletPoint('Meet in a safe, public place to inspect.'),
          _buildBulletPoint('Never go alone to meet a buyer / seller.'),
          _buildBulletPoint('Never pay without seeing the item first.'),
          _buildBulletPoint('Avoid wire transfers — use secure payment.'),
        ],
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(top: 6.h, right: 8.w, left: 4.w),
            width: 4.w,
            height: 4.w,
            decoration: const BoxDecoration(
              color: AppColors.subtitleTextColor,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.profileSubtitle.copyWith(
                fontSize: 11.sp,
                color: AppColors.subtitleTextColor,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
