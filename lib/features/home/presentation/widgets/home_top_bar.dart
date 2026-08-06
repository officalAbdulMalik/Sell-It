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
import 'package:cell_it/features/home/presentation/widgets/home_location_row.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';

class HomeTopBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeTopBar({super.key});

  @override
  Size get preferredSize => Size.fromHeight(75.h);

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    return SafeArea(
      child: Container(
        padding: isTablet
            ? EdgeInsets.only(left: 33.w, right: 34.w)
            : EdgeInsets.symmetric(horizontal: 16.w),
        color: AppColors.whiteColor,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sell It',
                        style: AppTextStyles.title.copyWith(fontSize: 20.sp),
                      ),
                      SizedBox(height: 2.h),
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
                              fontSize: 12.sp,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                if (isTablet) ...[
                  const HomeLocationRow(),
                  SizedBox(width: 24.w),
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
                SizedBox(width: 14.w),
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
                  SizedBox(width: 14.w),
                  BlocBuilder<ProfileBloc, ProfileState>(
                    builder: (context, state) {
                      String initials = 'U';
                      if (state is ProfileLoaded &&
                          state.profileData.name != null &&
                          state.profileData.name!.isNotEmpty) {
                        final parts = state.profileData.name!.trim().split(' ');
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
                            height: 46.h,
                            width: 46.w,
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
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 2.h,
                            child: Container(
                              height: 12.h,
                              width: 12.w,
                              decoration: BoxDecoration(
                                color: AppColors.liveColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.whiteColor,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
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
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 46.h,
          width: 46.w,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.bgColor,
            shape: BoxShape.circle,
          ),
          child: Image.asset(
            imagePath,
            height: 20.h,
            width: 20.w,
            fit: BoxFit.contain,
          ),
        ),
        if (badgeCount != null)
          Positioned(
            right: -2.w,
            top: -7.h,
            child: Container(
              width: 17.w,
              height: 18.h,
              decoration: const BoxDecoration(
                color: AppColors.redColor1,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '$badgeCount',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 10.sp,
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
