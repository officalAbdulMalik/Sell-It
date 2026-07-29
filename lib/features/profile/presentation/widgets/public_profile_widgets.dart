import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/features/home/presentation/widgets/home_product_card.dart';
import 'package:cell_it/features/profile/data/models/public_profile_model.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_message_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// -- User Info Card -------------------------------------------------------------

class UserInfoCard extends StatelessWidget {
  final PublicProfileInfo? profile;

  const UserInfoCard({super.key, this.profile});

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
                profile?.name ?? 'Unknown User',
                style: AppTextStyles.profileTitle.copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.blackTextColor,
                ),
              ),
              SizedBox(width: 5.w),
              Image.asset(AppImages.verified, height: 15.h, width: 15.w),
            ],
          ),
          SizedBox(height: 5.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Image.asset(
                      AppImages.locationIcon,
                      height: 15.h,
                      width: 15.w,
                    ),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        profile?.address != null && profile!.address!.isNotEmpty
                            ? profile!.address!
                            : 'No Location',
                        style: AppTextStyles.cardText3,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                profile?.createdAt != null
                    ? 'Member since ${profile!.createdAt!.substring(0, 4)}'
                    : '',
                style: AppTextStyles.cardText3,
              ),
            ],
          ),
          SizedBox(height: 5.h),
          Row(
            children: [
              Container(
                width: 6.w,
                height: 6.w,
                decoration: const BoxDecoration(
                  color: AppColors.greenCheckColor,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 5.w),
              Text(
                'Active now',
                style: AppTextStyles.descriptions2.copyWith(
                  fontSize: 10.sp,
                  color: AppColors.greenCheckColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// -- Performance Card -----------------------------------------------------------

class PerformanceCard extends StatelessWidget {
  final Performance performance;

  const PerformanceCard({super.key, required this.performance});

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
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.limitColor,
            ),
          ),
          SizedBox(height: 16.h),
          _buildPerformanceItem(
            imagPath: AppImages.increaseLimit,
            iconColor: AppColors.stepperTextColor,
            title: 'Avg. Response Time',
            subtitle: performance.avgResponseTime ?? 'N/A',
          ),
          SizedBox(height: 12.h),
          _buildPerformanceItem(
            imagPath: AppImages.responseRate,
            iconColor: AppColors.liveColor,
            title: 'Response Rate',
            subtitle: '${performance.responseRate ?? 0}% of messages',
          ),
          SizedBox(height: 12.h),
          _buildPerformanceItem(
            imagPath: AppImages.recently,
            iconColor: AppColors.intigoColor,
            title: 'Last Responded',
            subtitle: performance.lastResponded != null ? 'Recently' : 'N/A',
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceItem({
    required String imagPath,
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
            child: Image.asset(imagPath, height: 18.h, width: 14.w),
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

// -- About Card -----------------------------------------------------------------

class AboutCard extends StatefulWidget {
  final String bio;

  const AboutCard({super.key, required this.bio});

  @override
  State<AboutCard> createState() => _AboutCardState();
}

class _AboutCardState extends State<AboutCard> {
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
            widget.bio,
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
                  _isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.arrow_forward_ios,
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

// -- Safety Tips Card -----------------------------------------------------------

class SafetyTipsCard extends StatelessWidget {
  const SafetyTipsCard({super.key});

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

// -- Profile Options Bottom Sheet -----------------------------------------------

class ProfileOptionsBottomSheet extends StatelessWidget {
  const ProfileOptionsBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: 12.h,
        bottom: MediaQuery.of(context).padding.bottom + 16.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.ScrollColor,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ),
          SizedBox(height: 24.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  behavior: HitTestBehavior.opaque,
                  child: Image.asset(
                    AppImages.arrowleft,
                    height: 24.h,
                    width: 24.w,
                  ),
                ),
                SizedBox(width: 16.w),
                Text('Options', style: AppTextStyles.headerText),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          _buildOptionItem(
            context: context,
            imagePath: AppImages.reportuser,
            label: 'Report User',
            color: AppColors.blackTextColor,
            onTap: () {
              Navigator.pop(context);
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const ReportUserBottomSheet(),
              );
            },
          ),
          _buildOptionItem(
            context: context,
            imagePath: AppImages.blockuser,
            label: 'Block User',
            color: AppColors.blackTextColor,
            onTap: () {
              Navigator.pop(context);
              showDialog(
                context: context,
                builder: (context) => ActionConfirmationDialog(
                  title: 'Block User',
                  subtitle: 'Are you sure you want to block this\nUser?',
                  isDestructive: true,
                  onYes: () {
                    Navigator.pop(context);
                  },
                ),
              );
            },
          ),
          SizedBox(height: 8.h),
        ],
      ),
    );
  }

  Widget _buildOptionItem({
    required BuildContext context,
    required String imagePath,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 16.h),
        child: Row(
          children: [
            Image.asset(imagePath, height: 17.h, width: 17.w),
            SizedBox(width: 28.w),
            Text(label, style: AppTextStyles.title9.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}

// -- Profile Skeleton -----------------------------------------------------------

class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(bottom: 16.h),
            child: ProfileShimmer(width: 80.r, height: 80.r, radius: 40.r),
          ),
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.borderOutlineColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProfileShimmer(width: 150.w, height: 20.h),
                SizedBox(height: 16.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ProfileShimmer(width: 120.w, height: 16.h),
                    ProfileShimmer(width: 100.w, height: 16.h),
                  ],
                ),
                SizedBox(height: 12.h),
                ProfileShimmer(width: 100.w, height: 16.h),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.borderOutlineColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProfileShimmer(width: 120.w, height: 20.h),
                SizedBox(height: 16.h),
                ProfileShimmer(
                  width: double.infinity,
                  height: 50.h,
                  radius: 12.r,
                ),
                SizedBox(height: 12.h),
                ProfileShimmer(
                  width: double.infinity,
                  height: 50.h,
                  radius: 12.r,
                ),
                SizedBox(height: 12.h),
                ProfileShimmer(
                  width: double.infinity,
                  height: 50.h,
                  radius: 12.r,
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ProfileShimmer(width: 120.w, height: 20.h),
              ProfileShimmer(width: 60.w, height: 16.h),
            ],
          ),
          SizedBox(height: 16.h),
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
              return ProfileShimmer(
                width: double.infinity,
                height: double.infinity,
                radius: 22.r,
              );
            },
          ),
        ],
      ),
    );
  }
}

// -- Shimmer Placeholder --------------------------------------------------------

class ProfileShimmer extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const ProfileShimmer({
    super.key,
    required this.width,
    required this.height,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.borderOutlineColor,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

// -- Section Header -------------------------------------------------------------

class SectionHeader extends StatelessWidget {
  final String title;
  final String countLabel;
  final VoidCallback onSeeAll;

  const SectionHeader({
    super.key,
    required this.title,
    required this.countLabel,
    required this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTextStyles.profileTitle.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.titleTextColor,
          ),
        ),
        GestureDetector(
          onTap: onSeeAll,
          child: Text(
            countLabel,
            style: AppTextStyles.profileSubtitle.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.stepperTextColor,
            ),
          ),
        ),
      ],
    );
  }
}

// -- Listings Grid --------------------------------------------------------------

class ListingsGrid extends StatelessWidget {
  final List<dynamic> items;
  final String tag;
  final String address;
  final String emptyText;

  const ListingsGrid({
    super.key,
    required this.items,
    required this.tag,
    required this.address,
    required this.emptyText,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return Text(emptyText);

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: 0.62,
      ),
      itemCount: items.length > 2 ? 2 : items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return HomeProductCard(
          product: HomeProductData(
            id: item.id ?? '',
            title: item.aiAnalysis?.suggestedTitle ?? 'No Title',
            price: 'Rs ${item.aiAnalysis?.estimatedMarketPrice ?? 0}',
            location: address,
            timeAgo: item.createdAt != null ? 'Recently' : '',
            tag: tag,
            imageUrl: item.extractedImages?.isNotEmpty == true
                ? ApiUrl.resolveUrl(item.extractedImages!.first)
                : AppImages.appIcon,
          ),
        );
      },
    );
  }
}
