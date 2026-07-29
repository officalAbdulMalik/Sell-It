import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/features/home/presentation/widgets/home_product_card.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_state.dart';
import 'package:cell_it/features/profile/presentation/screens/all_listings_screen.dart';
import 'package:cell_it/features/profile/presentation/widgets/public_profile_widgets.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';

class PublicProfileScreen extends StatelessWidget {
  const PublicProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        backgroundColor: AppColors.whiteColor,
        elevation: 0,
        leading: Padding(
          padding: EdgeInsets.only(left: 10.w),
          child: IconButton(
            icon: Image.asset(
              AppImages.arrowleft,
              width: isLandscape ? 24 : 24.w,
              height: isLandscape ? 24 : 24.w,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Text(
          'Public Profile',
          style: AppTextStyles.profileTitle.copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.blackTextColor,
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
                      final url =
                          'https://cellit.app/profile/${profile?.id ?? ''}';
                      SharePlus.instance.share(
                        ShareParams(
                          text: 'Check out $name profile on Cell It! $url',
                        ),
                      );
                    } else {
                      SharePlus.instance.share(
                        ShareParams(
                          text:
                              'Check out this profile on Cell It! https://cellit.app',
                        ),
                      );
                    }
                  },
                  child: Container(
                    width: isLandscape ? 32 : 34.w,
                    height: isLandscape ? 32 : 34.w,
                    decoration: const BoxDecoration(
                      color: AppColors.containerColor,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Image.asset(
                      AppImages.share,
                      height: isLandscape ? 13 : 13.h,
                      width: isLandscape ? 13 : 13.w,
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                InkWell(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => const ProfileOptionsBottomSheet(),
                    );
                  },
                  child: Container(
                    width: isLandscape ? 32 : 32.w,
                    height: isLandscape ? 32 : 32.w,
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
                      size: isLandscape ? 18 : 18.sp,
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
              return const ProfileSkeleton();
            } else if (state is PublicProfileError) {
              return Center(child: Text(state.message));
            } else if (state is PublicProfileLoaded) {
              final data = state.profileData;
              final profile = data.profile;
              final performance = data.performance;
              final listings = data.publishedListings?.data ?? [];
              final soldAds = data.soldAds?.data ?? [];

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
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
                    UserInfoCard(profile: profile),
                    SizedBox(height: 10.h),

                    // Performance Card
                    if (performance != null) ...[
                      PerformanceCard(performance: performance),
                      SizedBox(height: 16.h),
                    ],

                    // About Card
                    if (profile?.bio != null && profile!.bio!.isNotEmpty) ...[
                      AboutCard(bio: profile.bio!),
                      SizedBox(height: 24.h),
                    ],

                    // Published Listing Header
                    SectionHeader(
                      title: 'Published Listing',
                      countLabel:
                          'See All (${data.publishedListings?.count ?? 0})',
                      onSeeAll: () {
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
                    ),
                    SizedBox(height: 16.h),

                    // Published Listing Grid
                    ListingsGrid(
                      items: listings,
                      tag: 'NEW',
                      address: profile?.address ?? '',
                      emptyText: 'No published listings',
                    ),
                    SizedBox(height: 24.h),

                    // Sold Ads Header
                    SectionHeader(
                      title: 'Sold Ads',
                      countLabel: 'See All (${data.soldAds?.count ?? 0})',
                      onSeeAll: () {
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
                    ),
                    SizedBox(height: 16.h),

                    // Sold Ads Grid
                    ListingsGrid(
                      items: soldAds,
                      tag: 'SOLD',
                      address: profile?.address ?? '',
                      emptyText: 'No sold ads',
                    ),
                    SizedBox(height: 24.h),

                    // Safety Tips
                    const SafetyTipsCard(),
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
                  height: 44.h,
                  text: 'Call',
                  borderRadius: 13.r,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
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
                  height: 44.h,
                  borderRadius: 13.r,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  text: 'Chat',
                  backgroundColor: AppColors.stepperTextColor,
                  textColor: Colors.white,
                  iconcolor: Colors.white,
                  iconPath: AppImages.chatbuttonicon,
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
