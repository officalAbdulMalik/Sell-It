import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_event.dart';
import 'package:cell_it/features/profile/presentation/widgets/address_dialogs.dart';
import 'package:cell_it/features/profile/presentation/widgets/tablet/tablet_right_header.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_bloc.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_state.dart';
import 'package:cell_it/features/localization/presentation/widgets/language_bottom_sheet.dart';
import 'package:cell_it/l10n/app_localizations.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class TabletSettingsCard extends StatefulWidget {
  const TabletSettingsCard({super.key});

  @override
  State<TabletSettingsCard> createState() => _TabletSettingsCardState();
}

class _TabletSettingsCardState extends State<TabletSettingsCard> {
  int _selectedSettingsTabIndex = 0;

  final Map<String, bool> _notificationSettings = {
    'push': true,
    'myAds': true,
    'messages': true,
    'payments': true,
    'promotions': false,
    'activity': false,
    'security': false,
  };

  String _notificationLabel(AppLocalizations l10n, String id) {
    switch (id) {
      case 'push':
        return l10n.pushNotifications;
      case 'myAds':
        return l10n.myAds;
      case 'messages':
        return l10n.messages;
      case 'payments':
        return l10n.payments;
      case 'promotions':
        return l10n.promotionsOffers;
      case 'activity':
        return l10n.activity;
      default:
        return l10n.securityAlerts;
    }
  }

  bool _showPhoneInAds = true;
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _changePassword() {
    if (_oldPasswordController.text.trim().isEmpty ||
        _newPasswordController.text.trim().isEmpty ||
        _confirmPasswordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.fillAllPasswordFields),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }
    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.newPasswordMismatch),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    context.read<ProfileBloc>().add(
      ChangePasswordEvent(
        oldPassword: _oldPasswordController.text,
        newPassword: _newPasswordController.text,
      ),
    );
    _oldPasswordController.clear();
    _newPasswordController.clear();
    _confirmPasswordController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.passwordChangedSuccess),
        backgroundColor: Color(0xFF10B981),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNotificationTab = _selectedSettingsTabIndex == 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TabletRightHeader(
          title: isNotificationTab
              ? context.l10n.notificationSettings
              : context.l10n.accountSettings,
          subtitle: isNotificationTab
              ? context.l10n.notificationSettingsSubtitleTablet
              : context.l10n.accountSettingsSubtitle,
        ),
        SizedBox(height: 18.sp),
        // Pill Tabs: Notification | Account
        Row(
          children: [
            GestureDetector(
              onTap: () {
                setState(() {
                  _selectedSettingsTabIndex = 0;
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 20.sp,
                  vertical: 9.sp,
                ),
                decoration: BoxDecoration(
                  color: isNotificationTab
                      ? const Color(0xFF4C6FFF)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  context.l10n.notificationTab,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: isNotificationTab
                        ? Colors.white
                        : const Color(0xFF64748B),
                  ),
                ),
              ),
            ),
            SizedBox(width: 8.sp),
            GestureDetector(
              onTap: () {
                setState(() {
                  _selectedSettingsTabIndex = 1;
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 20.sp,
                  vertical: 9.sp,
                ),
                decoration: BoxDecoration(
                  color: !isNotificationTab
                      ? const Color(0xFF4C6FFF)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  context.l10n.account,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: !isNotificationTab
                        ? Colors.white
                        : const Color(0xFF64748B),
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 20.sp),
        if (isNotificationTab)
          // Notification Toggles List
          Column(
            children: _notificationSettings.entries.map((entry) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 10.sp),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _notificationLabel(context.l10n, entry.key),
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                    CupertinoSwitch(
                      value: entry.value,
                      activeTrackColor: const Color(0xFF4C6FFF),
                      onChanged: (val) {
                        setState(() {
                          _notificationSettings[entry.key] = val;
                        });
                      },
                    ),
                  ],
                ),
              );
            }).toList(),
          )
        else
          // Account Settings Content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Language row
              BlocBuilder<LocaleBloc, LocaleState>(
                builder: (context, localeState) => InkWell(
                  key: const ValueKey('settings_language_item'),
                  onTap: () => LanguageBottomSheet.show(context),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.language,
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1E293B),
                              ),
                            ),
                            SizedBox(height: 4.sp),
                            Text(
                              context.l10n.changeLanguage,
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 13.sp,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        LanguageBottomSheet.nativeName(
                          context,
                          localeState.locale,
                        ),
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF4C6FFF),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        size: 20.sp,
                        color: const Color(0xFF64748B),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 24.sp),
              // Show phone number in ads row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.showPhoneInAds,
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      SizedBox(height: 4.sp),
                      Text(
                        context.l10n.showPhoneInAdsSubtitle,
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 13.sp,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                  CupertinoSwitch(
                    value: _showPhoneInAds,
                    activeTrackColor: const Color(0xFF4C6FFF),
                    onChanged: (val) {
                      setState(() {
                        _showPhoneInAds = val;
                      });
                    },
                  ),
                ],
              ),
              SizedBox(height: 24.sp),
              // Change Password section header
              Text(
                context.l10n.changePasswordTitle,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E293B),
                ),
              ),
              SizedBox(height: 4.sp),
              Text(
                context.l10n.changePasswordSubtitle,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13.sp,
                  color: const Color(0xFF64748B),
                ),
              ),
              SizedBox(height: 18.sp),
              // Old Password
              Text(
                context.l10n.oldPassword,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E293B),
                ),
              ),
              SizedBox(height: 8.sp),
              CustomTextField(
                controller: _oldPasswordController,
                hintText: context.l10n.enterOldPassword,
                obscureText: true,
              ),
              SizedBox(height: 16.sp),
              // New Password
              Text(
                context.l10n.newPassword,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E293B),
                ),
              ),
              SizedBox(height: 8.sp),
              CustomTextField(
                controller: _newPasswordController,
                hintText: context.l10n.enterNewPassword,
                obscureText: true,
              ),
              SizedBox(height: 16.sp),
              // Confirm Password
              Text(
                context.l10n.confirmPassword,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E293B),
                ),
              ),
              SizedBox(height: 8.sp),
              CustomTextField(
                controller: _confirmPasswordController,
                hintText: context.l10n.enterNewPasswordAgain,
                obscureText: true,
              ),
              SizedBox(height: 20.sp),
              // Change Password Button
              SizedBox(
                width: 210.sp,
                height: 46.sp,
                child: ElevatedButton(
                  onPressed: _changePassword,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4C6FFF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    context.l10n.changePasswordTitle,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 28.sp),
              // Delete Account Row
              GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (dialogContext) {
                      return DeleteConfirmationCustomDialog(
                        title: context.l10n.deleteAccount,
                        subtitle: context.l10n.deleteAccountPermanentConfirm,
                        onYes: () {
                          context.read<ProfileBloc>().add(DeleteAccountEvent());
                          Navigator.pop(dialogContext);
                        },
                      );
                    },
                  );
                },
                behavior: HitTestBehavior.opaque,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 36.sp,
                      height: 36.sp,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFEE2E2),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.delete_outline_rounded,
                        size: 18.sp,
                        color: const Color(0xFFEF4444),
                      ),
                    ),
                    SizedBox(width: 12.sp),
                    Text(
                      context.l10n.deleteAccount,
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFEF4444),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.sp),
            ],
          ),
      ],
    );
  }
}
