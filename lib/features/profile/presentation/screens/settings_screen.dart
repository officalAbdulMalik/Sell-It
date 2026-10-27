import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/profile/presentation/screens/notification_settings_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/manage_account_screen.dart';
import 'package:cell_it/core/localization/app_locale.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_bloc.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_state.dart';
import 'package:cell_it/features/localization/presentation/widgets/language_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        titleSpacing: 0,
        backgroundColor: AppColors.bgColor,
        elevation: 0,
        leading: IconButton(
          padding: EdgeInsets.only(left: 32.sp),
          icon: Image.asset(
            AppImages.arrowleft,
            matchTextDirection: true,
            height: 24.sp,
            width: 24.sp,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Padding(
          padding: EdgeInsets.only(left: 10.sp),
          child: Text(
            context.l10n.settings,
            style: AppTextStyles.labelText1.copyWith(
              color: AppColors.blackTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        centerTitle: false,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 14.sp),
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
                title: context.l10n.notificationSettings,
                subtitle: context.l10n.notificationSettingsSubtitle,
                onTap: () {
                  PersistentNavBarNavigator.pushNewScreen(
                    context,
                    screen: const NotificationSettingsScreen(),
                    withNavBar: false,
                  );
                },
              ),
              Divider(
                height: 1,
                color: AppColors.borderOutlineColor,
                indent: 16.sp,
                endIndent: 16.sp,
              ),
              _buildSettingItem(
                context,
                iconPath: AppImages.manageaccount,
                title: context.l10n.manageAccount,
                subtitle: context.l10n.manageAccountSubtitle,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ManageAccountScreen(),
                    ),
                  );
                },
              ),
              Divider(
                height: 1,
                color: AppColors.borderOutlineColor,
                indent: 16.sp,
                endIndent: 16.sp,
              ),
              BlocBuilder<LocaleBloc, LocaleState>(
                builder: (context, localeState) => _buildSettingItem(
                  context,
                  key: const ValueKey('settings_language_item'),
                  icon: Icon(
                    Icons.language,
                    size: 20.sp,
                    color: AppColors.titleTextColor,
                  ),
                  title: context.l10n.language,
                  subtitle: context.l10n.changeLanguage,
                  value: LanguageBottomSheet.nativeName(
                    context,
                    localeState.locale,
                  ),
                  onTap: () => LanguageBottomSheet.show(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingItem(
    BuildContext context, {
    Key? key,
    String? iconPath,
    Widget? icon,
    required String title,
    required String subtitle,
    String? value,
    required VoidCallback onTap,
  }) {
    return ListTile(
      key: key,
      contentPadding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 8.sp),
      leading: icon ?? Image.asset(iconPath!, width: 20.sp, height: 20.sp),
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
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null)
            Text(
              value,
              style: AppTextStyles.bodyMedium20.copyWith(
                color: AppColors.profileSubtitleColor,
              ),
            ),
          Icon(
            Icons.chevron_right,
            color: AppColors.titleTextColor,
            size: 20.sp,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}
