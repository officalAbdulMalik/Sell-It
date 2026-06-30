import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/profile/presentation/screens/notification_settings_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/manage_account_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        backgroundColor: AppColors.whiteColor,
        elevation: 0,
        leading: IconButton(
          icon: Image.asset(AppImages.arrowleft, width: 24.w, height: 24.w),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Settings',
          style: AppTextStyles.labelText1.copyWith(
            color: AppColors.blackTextColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: false,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: AppColors.borderOutlineColor),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildSettingItem(
                context,
                iconPath: AppImages.managednotification,
                title: 'Notification Settings',
                subtitle: 'Recommendations and special communication',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NotificationSettingsScreen(),
                    ),
                  );
                },
              ),
              Divider(
                height: 1,
                color: AppColors.borderOutlineColor,
                indent: 16.w,
                endIndent: 16.w,
              ),
              _buildSettingItem(
                context,
                iconPath: AppImages.manageaccount,
                title: 'Manage Account',
                subtitle: 'Take action on account',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ManageAccountScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingItem(
    BuildContext context, {
    required String iconPath,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      leading: Image.asset(
        iconPath,
        width: 20.w,
        height: 20.w,
        color: AppColors.stepperTextColor,
      ),
      title: Text(
        title,
        style: AppTextStyles.buttonText1.copyWith(
          color: AppColors.titleTextColor,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.bodyMedium20.copyWith(
          color: AppColors.profileSubtitleColor,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: AppColors.titleTextColor,
        size: 20.sp,
      ),
      onTap: onTap,
    );
  }
}
