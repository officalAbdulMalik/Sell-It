import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/routes/routes_name.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/features/profile/presentation/screens/user_profile_screen.dart';
import 'package:cell_it/features/favorites/presentation/screens/favorite_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/increase_ad_limit_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/my_addresses_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/payment_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/settings_screen.dart';
import 'package:cell_it/features/profile/presentation/widgets/profile_item_widget.dart';
import 'package:cell_it/features/profile/presentation/widgets/feedback_bottom_sheet.dart';
import 'package:cell_it/features/profile/presentation/screens/help_and_support_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_state.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_event.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_event.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_event.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    context.read<ProfileBloc>().add(ClearProfileEvent());
    context.read<AddressBloc>().add(ClearAddresses());
    context.read<FavoriteBloc>().add(ClearFavorites());

    await TokenManager.instance.clearToken();
    await SharedPref.instance.clearAuth();
    if (context.mounted) {
      Navigator.of(
        context,
        rootNavigator: true,
      ).pushNamedAndRemoveUntil(RoutesName.login, (route) => false);
    }
  }

  void _showLogoutBottomSheet(BuildContext context) {
    AppBottomSheet.show(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (BuildContext bottomSheetContext) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.sp, vertical: 20.sp),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 40.sp,
                height: 4.sp,
                decoration: BoxDecoration(
                  color: AppColors.borderOutlineColor,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              SizedBox(height: 24.sp),
              Text(
                'Confirm Logout',
                style: AppTextStyles.title2.copyWith(fontSize: 20.sp),
              ),
              SizedBox(height: 12.sp),
              Text(
                'You\'re about to log out of your\naccount',
                textAlign: TextAlign.center,
                style: AppTextStyles.description,
              ),
              SizedBox(height: 32.sp),
              Row(
                children: [
                  Expanded(
                    child: ButtonComponent(
                      text: 'Cancel',
                      backgroundColor: Colors.transparent,
                      textColor: AppColors.blackTextColor,
                      showIconLeft: false,
                      showIcon: false,
                      onPressed: () => Navigator.pop(bottomSheetContext),
                    ),
                  ),
                  SizedBox(width: 16.sp),
                  Expanded(
                    child: ButtonComponent(
                      text: 'Confirm',
                      showIconLeft: false,
                      showIcon: false,
                      backgroundColor: AppColors.stepperTextColor,
                      onPressed: () {
                        Navigator.pop(bottomSheetContext);
                        _logout(context);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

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
                          return CircleAvatar(
                            radius: 30.r,
                            backgroundColor: AppColors.ScrollColor,
                            backgroundImage:
                                imageUrl != null && imageUrl.isNotEmpty
                                ? CachedNetworkImageProvider(
                                    ApiUrl.resolveUrl(imageUrl),
                                  )
                                : const AssetImage(AppImages.Avatar)
                                      as ImageProvider,
                          );
                        },
                      ),
                      SizedBox(width: 16.sp),
                      Expanded(
                        child: BlocBuilder<ProfileBloc, ProfileState>(
                          buildWhen: (previous, current) =>
                              current is ProfileLoaded ||
                              current is ProfileInitial,
                          builder: (context, state) {
                            String name = 'User';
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
                      iconPath:
                          AppImages.usercircle, // Placeholder from line 71
                      title: 'Profile',
                      subtitle: 'See how others view your profile',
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
                      iconPath: AppImages.adsleft, // Placeholder from line 72
                      title: 'Ads Left',
                      subtitle: ' ', // Empty or remove
                      trailing: Text(
                        '5',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.stepperTextColor, // Blue color
                        ),
                      ),
                      onTap: () {},
                    ),
                    ProfileItemWidget(
                      iconPath: AppImages.adslimit, // Placeholder from line 73
                      title: 'Increase Ad Limit',
                      subtitle: 'Increase your ad limit to post more',
                      iconSize: 22.sp, // Enlarged due to asset padding
                      onTap: () {
                        PersistentNavBarNavigator.pushNewScreen(
                          context,
                          screen: const IncreaseAdLimitScreen(),
                          withNavBar: false,
                        );
                      },
                    ),
                    ProfileItemWidget(
                      iconPath: AppImages.favourite, // Placeholder from line 74
                      title: 'Favourite',
                      subtitle: 'Manage your favourite items',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FavoriteScreen(),
                          ),
                        );
                      },
                    ),
                    // ProfileItemWidget(
                    //   iconPath: AppImages.mappin, // Placeholder from line 75
                    //   title: 'Payment Options',
                    //   subtitle: 'Manage payment methods and transactions',
                    //   onTap: () {
                    //     PersistentNavBarNavigator.pushNewScreen(
                    //       context,
                    //       screen: const PaymentScreen(),
                    //       withNavBar: false,
                    //     );
                    //   },
                    // ),
                    ProfileItemWidget(
                      iconPath: AppImages.mappin, // Placeholder from line 76
                      title: 'Addresses',
                      subtitle: 'Address and billing info',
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
                      iconPath: AppImages.setting, // Placeholder from line 77
                      title: 'Settings',
                      subtitle: 'Privacy and manage account',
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
                      iconPath: AppImages.userheart, // Extra placeholder
                      title: 'Feedback',
                      subtitle: 'Take a moment to let us know how we\'re doing',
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
                      iconPath: AppImages.helpsupport, // Extra placeholder
                      title: 'Help & Support',
                      subtitle: 'Help center and legal terms',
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
                onTap: () => _showLogoutBottomSheet(context),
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
                        // color: AppColors.redColor1,
                      ),
                      SizedBox(width: 16.sp),
                      Text(
                        'Logout',
                        style: AppTextStyles.profileTitle.copyWith(
                          color: AppColors.redColor1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Adding a large bottom spacer so the last item isn't hidden behind the fixed bottom navigation bar
              SizedBox(height: 100.sp),
            ],
          ),
        ),
      ),
    );
  }
}
