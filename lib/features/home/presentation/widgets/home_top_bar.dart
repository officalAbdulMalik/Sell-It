import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/widgets/bottom_sheets/help_center_bottom_sheet.dart';
import 'package:cell_it/core/widgets/bottom_sheets/notifications_bottom_sheet.dart';
import 'package:cell_it/features/notifications/presentation/bloc/notification_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_state.dart';
import 'package:cell_it/features/notifications/presentation/bloc/notification_bloc.dart';
import 'package:cell_it/features/notifications/presentation/bloc/notification_state.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/utils/responsive.dart';

import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/features/profile/presentation/screens/profile_screen.dart';

import 'package:cell_it/features/home/presentation/widgets/home_location_row.dart';

class HomeTopBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onAvatarTap;

  const HomeTopBar({super.key, this.onAvatarTap});

  @override
  Size get preferredSize =>
      Size.fromHeight(ScreenUtil().screenWidth > 600 ? 70.sp : 75.sp);

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    return SafeArea(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 16.sp : 16.sp,
          vertical: 10.sp,
        ),
        color: AppColors.whiteColor,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: isTablet ? 4.sp : 4.sp),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sell It',
                        style: AppTextStyles.title.copyWith(
                          fontSize: isTablet ? 20.sp : 20.sp,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: isTablet ? 2.sp : 2.sp),
                      BlocBuilder<ProfileBloc, ProfileState>(
                        builder: (context, state) {
                          String name = 'User';
                          if (state is ProfileLoaded &&
                              state.profileData.name != null) {
                            name = state.profileData.name!
                                .split(' ')
                                .first; // Use first name
                          }
                          return Text(
                            'Welcome back, $name',
                            style: AppTextStyles.bodyMedium16.copyWith(
                              fontSize: isTablet ? 13.sp : 12.sp,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          );
                        },
                      ),
                    ],
                  ),
                ),
                if (isTablet) ...[
                  const HomeLocationRow(),
                  SizedBox(width: 14.sp),
                ],
                GestureDetector(
                  onTap: () {
                    AppBottomSheet.show(
                      context: context,
                      useRootNavigator: true,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => const HelpCenterBottomSheet(),
                    );
                  },
                  child: const _HeaderActionButton(imagePath: AppImages.info),
                ),
                SizedBox(width: isTablet ? 12.sp : 14.sp),
                GestureDetector(
                  onTap: () {
                    context.read<NotificationBloc>().add(FetchNotifications());
                    AppBottomSheet.show(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      useRootNavigator: true,
                      builder: (context) => const NotificationsBottomSheet(),
                    );
                  },
                  child: BlocBuilder<NotificationBloc, NotificationState>(
                    builder: (context, state) {
                      return _HeaderActionButton(
                        imagePath: AppImages.notificationIcon,
                        badgeCount: state.unreadCount > 0
                            ? state.unreadCount
                            : null,
                      );
                    },
                  ),
                ),
                if (isTablet) ...[
                  SizedBox(width: 12.sp),
                  GestureDetector(
                    onTap: () {
                      AuthGate.check(context, () {
                        if (onAvatarTap != null) {
                          onAvatarTap!();
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProfileScreen(),
                            ),
                          );
                        }
                      });
                    },
                    child: BlocBuilder<ProfileBloc, ProfileState>(
                      builder: (context, state) {
                        String initials = 'U';
                        if (state is ProfileLoaded &&
                            state.profileData.name != null &&
                            state.profileData.name!.isNotEmpty) {
                          final parts = state.profileData.name!.trim().split(
                            ' ',
                          );
                          if (parts.length > 1 && parts[1].isNotEmpty) {
                            initials = '${parts[0][0]}${parts[1][0]}'
                                .toUpperCase();
                          } else {
                            initials = parts[0][0].toUpperCase();
                          }
                        }
                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              height: 42.sp,
                              width: 42.sp,
                              decoration: const BoxDecoration(
                                color: AppColors.primaryColor,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                initials,
                                style: TextStyle(
                                  color: AppColors.whiteColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14.sp,
                                ),
                              ),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 2.sp,
                              child: Container(
                                height: 10.sp,
                                width: 10.sp,
                                decoration: BoxDecoration(
                                  color: AppColors.liveColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.whiteColor,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  final String imagePath;
  final int? badgeCount;

  const _HeaderActionButton({required this.imagePath, this.badgeCount});

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: isTablet ? 42.sp : 46.sp,
          width: isTablet ? 42.sp : 46.sp,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.bgColor,
            shape: BoxShape.circle,
          ),
          child: Image.asset(
            imagePath,
            height: isTablet ? 20.sp : 20.sp,
            width: isTablet ? 20.sp : 20.sp,
            fit: BoxFit.contain,
          ),
        ),
        if (badgeCount != null)
          Positioned(
            right: -2.sp,
            top: isTablet ? -4.sp : -7.sp,
            child: Container(
              width: isTablet ? 16.sp : 17.sp,
              height: isTablet ? 16.sp : 18.sp,
              decoration: const BoxDecoration(
                color: AppColors.redColor1,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '$badgeCount',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: isTablet ? 9.sp : 10.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.whiteColor,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
