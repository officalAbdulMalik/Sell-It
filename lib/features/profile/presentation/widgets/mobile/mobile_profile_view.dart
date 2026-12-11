import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/core/widgets/user_avatar.dart';
import 'package:cell_it/features/favorites/presentation/screens/favorite_screen.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_state.dart';
import 'package:cell_it/features/profile/presentation/screens/help_and_support_screen.dart';
// HIDDEN: Increase Ad Limit — feature not released. Restore with its ProfileItemWidget below.
// import 'package:cell_it/features/profile/presentation/screens/increase_ad_limit_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/my_addresses_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/settings_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/user_profile_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/video_feed_screen.dart';
import 'package:cell_it/features/profile/presentation/widgets/feedback_bottom_sheet.dart';
import 'package:cell_it/features/profile/presentation/widgets/logout_bottom_sheet.dart';
import 'package:cell_it/features/profile/presentation/widgets/profile_item_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class MobileProfileView extends StatelessWidget {
  final VoidCallback? onLogout;

  const MobileProfileView({super.key, this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // User Header Card
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const UserProfileScreen(),
                    ),
                  );
                },
                child: Container(
                  padding: EdgeInsets.all(16.sp),
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Row(
                    children: [
                      BlocBuilder<ProfileBloc, ProfileState>(
                        buildWhen: (previous, current) =>
                            current is ProfileLoaded ||
                            current is ProfileInitial,
                        builder: (context, state) {
                          String? imageUrl;
                          if (state is ProfileLoaded) {
                            imageUrl = state.profileData.profileImage;
                          }
                          return UserAvatar(radius: 30.r, imageUrl: imageUrl);
                        },
                      ),
                      SizedBox(width: 16.sp),
                      Expanded(
                        child: BlocBuilder<ProfileBloc, ProfileState>(
                          buildWhen: (previous, current) =>
                              current is ProfileLoaded ||
                              current is ProfileInitial,
                          builder: (context, state) {
                            String name = context.l10n.user;
                            String email = 'user@example.com';
                            if (state is ProfileLoaded) {
                              name = state.profileData.name ?? name;
                              email = state.profileData.email ?? email;
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: AppTextStyles.profileTitle.copyWith(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 6.sp),
                                Text(
                                  email,
                                  style: AppTextStyles.profileSubtitle.copyWith(
                                    fontSize: 16.sp,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 10.sp),

              // Menu List Card
              Container(
                decoration: BoxDecoration(
                  color: AppColors.whiteColor,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: AppColors.borderOutlineColor),
                ),
                child: Column(
                  children: [
                    ProfileItemWidget(
                      iconPath: AppImages.usercircle,
                      title: context.l10n.profile,
                      subtitle: context.l10n.profileSeeOthersView,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const UserProfileScreen(),
                          ),
                        );
                      },
                    ),
                    ProfileItemWidget(
                      iconData: Icons.smart_display_rounded,
                      iconColor: AppColors.blackColor,
                      iconSize: 18.sp,
                      title: context.l10n.videoFeed,
                      subtitle: context.l10n.videoFeedSubtitle,
                      onTap: () {
                        PersistentNavBarNavigator.pushNewScreen(
                          context,
                          screen: const VideoFeedScreen(),
                          withNavBar: false,
                        );
                      },
                    ),
                    ProfileItemWidget(
                      iconPath: AppImages.adsleft,
                      title: context.l10n.adsLeftTitle,
                      subtitle: ' ',
                      trailing: Text(
                        '5',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.stepperTextColor,
                        ),
                      ),
                      onTap: () {},
                    ),
                    // ─── HIDDEN: Increase Ad Limit — feature not released (no backend endpoints yet). Restore by uncommenting.
                    // ProfileItemWidget(
                      // iconPath: AppImages.adslimit,
                      // title: context.l10n.increaseAdLimit,
                      // subtitle: context.l10n.increaseAdLimitSubtitle,
                      // iconSize: 22.sp,
                      // onTap: () {
                        // PersistentNavBarNavigator.pushNewScreen(
                          // context,
                          // screen: const IncreaseAdLimitScreen(),
                          // withNavBar: false,
                        // );
                      // },
                    // ),
                    ProfileItemWidget(
                      iconPath: AppImages.favourite,
                      title: context.l10n.favourite,
                      subtitle: context.l10n.favouriteSubtitle,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FavoriteScreen(),
                          ),
                        );
                      },
                    ),
                    ProfileItemWidget(
                      iconPath: AppImages.mappin,
                      title: context.l10n.addresses,
                      subtitle: context.l10n.addressesSubtitle,
                      onTap: () {
                        AuthGate.check(context, () {
                          PersistentNavBarNavigator.pushNewScreen(
                            context,
                            screen: MyAddressesScreen(),
                            withNavBar: false,
                          );
                        });
                      },
                    ),
                    ProfileItemWidget(
                      iconPath: AppImages.setting,
                      title: context.l10n.settings,
                      subtitle: context.l10n.settingsSubtitle,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SettingsScreen(),
                          ),
                        );
                      },
                    ),
                    ProfileItemWidget(
                      iconPath: AppImages.userheart,
                      title: context.l10n.feedback,
                      subtitle: context.l10n.feedbackSubtitleShort,
                      onTap: () {
                        AppBottomSheet.show(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          useRootNavigator: true,
                          builder: (context) => const FeedbackBottomSheet(),
                        );
                      },
                    ),
                    ProfileItemWidget(
                      iconPath: AppImages.helpsupport,
                      title: context.l10n.helpAndSupport,
                      subtitle: context.l10n.helpSupportSubtitle,
                      showBottomBorder: false,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HelpAndSupportScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.sp),

              // Logout Card
              InkWell(
                onTap: onLogout ?? () => LogoutBottomSheet.show(context),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    vertical: 16.sp,
                    horizontal: 24.sp,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: AppColors.borderOutlineColor),
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        AppImages.logout,
                        width: 24.sp,
                        height: 24.sp,
                      ),
                      SizedBox(width: 16.sp),
                      Text(
                        context.l10n.logout,
                        style: AppTextStyles.profileTitle.copyWith(
                          color: AppColors.redColor1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 100.sp),
            ],
          ),
        ),
      ),
    );
  }
}
