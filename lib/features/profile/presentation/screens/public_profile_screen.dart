import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/features/home/presentation/widgets/home_product_card.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/features/profile/presentation/screens/all_listings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/features/profile/data/models/public_profile_model.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_state.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_message_widget.dart';

import 'package:share_plus/share_plus.dart';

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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: () {
                    final state = context.read<PublicProfileBloc>().state;
                    if (state is PublicProfileLoaded) {
                      final profile = state.profileData.profile;
                      final name = profile?.name ?? "this user's";
                      final url = 'https://cellit.app/profile/${profile?.id ?? ''}';
                      Share.share('Check out $name profile on Cell It! $url');
                    } else {
                      // ignore: deprecated_member_use
                      Share.share(
                        'Check out this profile on Cell It! https://cellit.app',
                      );
                    }
                  },
                  child: Container(
                    width: 32.w,
                    height: 32.w,
                    decoration: const BoxDecoration(
                      color: AppColors.titleTextColor,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Image.asset(AppImages.share, height: 13.h, width: 13.w),
                  ),
                ),
                SizedBox(width: 12.w),
                InkWell(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => const _ProfileOptionsBottomSheet(),
                    );
                  },
                  child: Container(
                    width: 32.w,
                    height: 32.w,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.28),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                        width: 1,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.more_vert,
                      color: AppColors.whiteColor,
                      size: 18.sp,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<PublicProfileBloc, PublicProfileState>(
          builder: (context, state) {
            if (state is PublicProfileLoading) {
              return const _ProfileSkeleton();
            } else if (state is PublicProfileError) {
              return Center(child: Text(state.message));
            } else if (state is PublicProfileLoaded) {
              final data = state.profileData;
              final profile = data.profile;
              final performance = data.performance;
              final listings = data.publishedListings?.data ?? [];
              final soldAds = data.soldAds?.data ?? [];

              return SingleChildScrollView(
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
                        backgroundImage:
                            profile?.profileImage != null &&
                                profile!.profileImage!.isNotEmpty
                            ? CachedNetworkImageProvider(
                                ApiUrl.resolveUrl(profile.profileImage!),
                              )
                            : const AssetImage(AppImages.Avatar)
                                  as ImageProvider,
                      ),
                    ),

                    // User Info Card
                    _UserInfoCard(profile: profile),
                    SizedBox(height: 16.h),

                    // Performance Card
                    if (performance != null) ...[
                      _PerformanceCard(performance: performance),
                      SizedBox(height: 16.h),
                    ],

                    // About Card
                    if (profile?.bio != null && profile!.bio!.isNotEmpty) ...[
                      _AboutCard(bio: profile.bio!),
                      SizedBox(height: 24.h),
                    ],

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
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AllListingsScreen(
                                  title: 'Published Listings',
                                  listings: listings,
                                  address: profile?.address ?? '',
                                ),
                              ),
                            );
                          },
                          child: Text(
                            'See All (${data.publishedListings?.count ?? 0})',
                            style: AppTextStyles.profileSubtitle.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.stepperTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),

                    // Published Listing Grid
                    if (listings.isNotEmpty)
                      GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12.w,
                          mainAxisSpacing: 12.h,
                          childAspectRatio: 0.62,
                        ),
                        itemCount: listings.length > 2 ? 2 : listings.length,
                        itemBuilder: (context, index) {
                          final item = listings[index];
                          return HomeProductCard(
                            product: HomeProductData(
                              id: item.id ?? '',
                              title:
                                  item.aiAnalysis?.suggestedTitle ?? 'No Title',
                              price:
                                  'Rs ${item.aiAnalysis?.estimatedMarketPrice ?? 0}',
                              location: profile?.address ?? '',
                              timeAgo: item.createdAt != null ? 'Recently' : '',
                              tag: 'NEW',
                              imageUrl: item.extractedImages?.isNotEmpty == true
                                  ? ApiUrl.resolveUrl(
                                      item.extractedImages!.first,
                                    )
                                  : AppImages.appIcon,
                            ),
                          );
                        },
                      )
                    else
                      const Text('No published listings'),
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
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AllListingsScreen(
                                  title: 'Sold Ads',
                                  listings: soldAds,
                                  address: profile?.address ?? '',
                                ),
                              ),
                            );
                          },
                          child: Text(
                            'See All (${data.soldAds?.count ?? 0})',
                            style: AppTextStyles.profileSubtitle.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.stepperTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),

                    // Sold Ads Grid
                    if (soldAds.isNotEmpty)
                      GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12.w,
                          mainAxisSpacing: 12.h,
                          childAspectRatio: 0.62,
                        ),
                        itemCount: soldAds.length > 2 ? 2 : soldAds.length,
                        itemBuilder: (context, index) {
                          final item = soldAds[index];
                          return HomeProductCard(
                            product: HomeProductData(
                              id: item.id ?? '',
                              title:
                                  item.aiAnalysis?.suggestedTitle ?? 'No Title',
                              price:
                                  'Rs ${item.aiAnalysis?.estimatedMarketPrice ?? 0}',
                              location: profile?.address ?? '',
                              timeAgo: item.createdAt != null ? 'Recently' : '',
                              tag: 'SOLD',
                              imageUrl: item.extractedImages?.isNotEmpty == true
                                  ? ApiUrl.resolveUrl(
                                      item.extractedImages!.first,
                                    )
                                  : AppImages.appIcon,
                            ),
                          );
                        },
                      )
                    else
                      const Text('No sold ads'),
                    SizedBox(height: 24.h),

                    // Safety Tips
                    _SafetyTipsCard(),
                    SizedBox(height: 24.h),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          },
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
  final PublicProfileInfo? profile;

  const _UserInfoCard({this.profile});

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
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      color: AppColors.stepperTextColor,
                      size: 16.sp,
                    ),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        profile?.address != null && profile!.address!.isNotEmpty
                            ? profile!.address!
                            : 'No Location',
                        style: AppTextStyles.profileSubtitle.copyWith(
                          fontSize: 12.sp,
                          color: AppColors.subtitleTextColor,
                        ),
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
                'Active now', 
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

class _ProfileOptionsBottomSheet extends StatelessWidget {
  const _ProfileOptionsBottomSheet();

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

class _PerformanceCard extends StatelessWidget {
  final Performance performance;

  const _PerformanceCard({required this.performance});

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
            subtitle: performance.avgResponseTime ?? 'N/A',
          ),
          SizedBox(height: 12.h),
          _buildPerformanceItem(
            icon: Icons.check_circle_outline,
            iconColor: AppColors.liveColor,
            title: 'Response Rate',
            subtitle: '${performance.responseRate ?? 0}% of messages',
          ),
          SizedBox(height: 12.h),
          _buildPerformanceItem(
            icon: Icons.sync_alt,
            iconColor: AppColors.intigoColor,
            title: 'Last Responded',
            subtitle: performance.lastResponded != null
                ? 'Recently' // Date formatting can go here if needed
                : 'N/A',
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
            child: Icon(icon, color: iconColor, size: 20.sp),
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
  final String bio;

  const _AboutCard({required this.bio});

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

class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar Skeleton
          Container(
            margin: EdgeInsets.only(bottom: 16.h),
            child: _Shimmer(width: 80.r, height: 80.r, radius: 40.r),
          ),

          // User Info Skeleton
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
                _Shimmer(width: 150.w, height: 20.h),
                SizedBox(height: 16.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _Shimmer(width: 120.w, height: 16.h),
                    _Shimmer(width: 100.w, height: 16.h),
                  ],
                ),
                SizedBox(height: 12.h),
                _Shimmer(width: 100.w, height: 16.h),
              ],
            ),
          ),
          SizedBox(height: 16.h),

          // Performance Skeleton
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
                _Shimmer(width: 120.w, height: 20.h),
                SizedBox(height: 16.h),
                _Shimmer(width: double.infinity, height: 50.h, radius: 12.r),
                SizedBox(height: 12.h),
                _Shimmer(width: double.infinity, height: 50.h, radius: 12.r),
                SizedBox(height: 12.h),
                _Shimmer(width: double.infinity, height: 50.h, radius: 12.r),
              ],
            ),
          ),
          SizedBox(height: 16.h),

          // Listings Grid Skeleton
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Shimmer(width: 120.w, height: 20.h),
              _Shimmer(width: 60.w, height: 16.h),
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
              return _Shimmer(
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

class _Shimmer extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const _Shimmer({required this.width, required this.height, this.radius = 8});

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
