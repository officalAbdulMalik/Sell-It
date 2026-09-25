import 'dart:io';

import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/core/widgets/user_avatar.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_event.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_event.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_state.dart';
import 'package:cell_it/features/profile/presentation/widgets/profile_item_widget.dart';
import 'package:cell_it/features/profile/presentation/widgets/tablet/profile_tablet_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TabletProfileSidebar extends StatelessWidget {
  final ProfileTabletSection selectedSection;
  final ValueChanged<ProfileTabletSection> onSectionSelected;
  final VoidCallback onLogoutTap;
  final File? pickedImage;

  const TabletProfileSidebar({
    super.key,
    required this.selectedSection,
    required this.onSectionSelected,
    required this.onLogoutTap,
    this.pickedImage,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 310.sp,
      child: SingleChildScrollView(
        child: Column(
          children: [
            // User Info Card
            Container(
              padding: EdgeInsets.all(16.sp),
              decoration: BoxDecoration(
                color: AppColors.whiteColor,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: BlocBuilder<ProfileBloc, ProfileState>(
                builder: (context, state) {
                  String? imageUrl;
                  String name = 'User';
                  String email = 'user@example.com';
                  if (state is ProfileLoaded) {
                    imageUrl = state.profileData.profileImage;
                    name = state.profileData.name ?? name;
                    email = state.profileData.email ?? email;
                  }
                  return Row(
                    children: [
                      UserAvatar(
                        radius: 26.r,
                        imageFile: pickedImage,
                        imageUrl: imageUrl,
                      ),
                      SizedBox(width: 14.sp),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1E293B),
                              ),
                            ),
                            SizedBox(height: 3.sp),
                            Text(
                              email,
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 12.sp,
                                color: const Color(0xFF64748B),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            SizedBox(height: 16.sp),
            // Menu List Card
            Container(
              decoration: BoxDecoration(
                color: AppColors.whiteColor,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                children: [
                  ProfileItemWidget(
                    iconPath: AppImages.usercircle,
                    title: 'Profile',
                    subtitle: 'See how others view your profile',
                    isSelected: selectedSection ==
                            ProfileTabletSection.editProfile ||
                        selectedSection == ProfileTabletSection.publicProfile,
                    onTap: () {
                      onSectionSelected(ProfileTabletSection.editProfile);
                    },
                  ),
                  ProfileItemWidget(
                    iconPath: AppImages.favourite,
                    title: 'Favourite',
                    subtitle: 'Manage your favourite items',
                    isSelected:
                        selectedSection == ProfileTabletSection.favourite,
                    onTap: () {
                      context
                          .read<FavoriteBloc>()
                          .add(const LoadFavorites());
                      onSectionSelected(ProfileTabletSection.favourite);
                    },
                  ),
                  ProfileItemWidget(
                    iconPath: AppImages.mappin,
                    title: 'Addresses',
                    subtitle: 'Address and billing info',
                    isSelected: selectedSection ==
                            ProfileTabletSection.addresses ||
                        selectedSection == ProfileTabletSection.addAddress ||
                        selectedSection == ProfileTabletSection.editAddress,
                    onTap: () {
                      context.read<AddressBloc>().add(LoadAddresses());
                      onSectionSelected(ProfileTabletSection.addresses);
                    },
                  ),
                  ProfileItemWidget(
                    iconPath: AppImages.setting,
                    title: 'Settings',
                    subtitle: 'Privacy and manage account',
                    isSelected: selectedSection ==
                            ProfileTabletSection.settings ||
                        selectedSection ==
                            ProfileTabletSection.notificationSettings ||
                        selectedSection ==
                            ProfileTabletSection.manageAccount ||
                        selectedSection ==
                            ProfileTabletSection.changePassword,
                    onTap: () {
                      onSectionSelected(ProfileTabletSection.settings);
                    },
                  ),
                  ProfileItemWidget(
                    iconPath: AppImages.userheart,
                    title: 'Feedback',
                    subtitle:
                        'Take a moment to let us know how we\'re doing',
                    isSelected:
                        selectedSection == ProfileTabletSection.feedback,
                    onTap: () {
                      onSectionSelected(ProfileTabletSection.feedback);
                    },
                  ),
                  ProfileItemWidget(
                    iconPath: AppImages.helpsupport,
                    title: 'Help & Support',
                    subtitle: 'Help center and legal terms',
                    showBottomBorder: false,
                    isSelected:
                        selectedSection == ProfileTabletSection.helpAndSupport,
                    onTap: () {
                      onSectionSelected(ProfileTabletSection.helpAndSupport);
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.sp),
            // Logout Card
            InkWell(
              onTap: onLogoutTap,
              borderRadius: BorderRadius.circular(16.r),
              child: Container(
                padding: EdgeInsets.symmetric(
                  vertical: 16.sp,
                  horizontal: 20.sp,
                ),
                decoration: BoxDecoration(
                  color: AppColors.whiteColor,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Row(
                  children: [
                    Image.asset(
                      AppImages.logout,
                      width: 22.sp,
                      height: 22.sp,
                    ),
                    SizedBox(width: 14.sp),
                    Text(
                      'Logout',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        color: AppColors.redColor1,
                        fontWeight: FontWeight.w600,
                        fontSize: 14.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
