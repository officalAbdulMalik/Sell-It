import 'dart:convert';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/custom_app_bar.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:cell_it/core/utils/notification_setting_l10n.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen>
    with WidgetsBindingObserver {
  static const String _settingsPrefKey = 'notification_settings_preferences';

  final Map<String, bool> _settings = {
    'Push Notifications': true,
    'My Ads': true,
    'Messages': true,
    'Payments': true,
    'Promotions & Offers': false,
    'Activity': false,
    'Security Alerts': false,
  };

  bool _hasPermission = false;
  bool _isCheckingPermission = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSavedSettings();
    _checkPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // When returning to app after changing device settings, re-check permission automatically
    if (state == AppLifecycleState.resumed) {
      _checkPermission();
    }
  }

  /// Robust permission check across Firebase Messaging and Android Local Notifications
  Future<void> _checkPermission() async {
    bool hasPerm = false;

    // 1. Check via Firebase Messaging (Works for iOS & Android)
    try {
      final settings = await FirebaseMessaging.instance
          .getNotificationSettings();
      debugPrint(
        '[NotificationCheck] Firebase Status: ${settings.authorizationStatus}',
      );
      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        hasPerm = true;
      }
    } catch (e) {
      debugPrint('[NotificationCheck] Firebase error: $e');
    }

    // 2. Check via Android Notification Manager (Android 13+ & App Notification toggle)
    if (!hasPerm) {
      try {
        final androidPlugin = FlutterLocalNotificationsPlugin()
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final areEnabled = await androidPlugin?.areNotificationsEnabled();
        debugPrint(
          '[NotificationCheck] Android areNotificationsEnabled: $areEnabled',
        );
        if (areEnabled == true) {
          hasPerm = true;
        }
      } catch (e) {
        debugPrint('[NotificationCheck] Android plugin error: $e');
      }
    }

    debugPrint('[NotificationCheck] Final Resolved Permission: $hasPerm');

    if (mounted) {
      setState(() {
        _hasPermission = hasPerm;
        _isCheckingPermission = false;
      });
    }
  }

  Future<void> _loadSavedSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedStr = prefs.getString(_settingsPrefKey);
      if (savedStr != null && savedStr.isNotEmpty) {
        final Map<String, dynamic> decoded = jsonDecode(savedStr);
        if (mounted) {
          setState(() {
            decoded.forEach((key, value) {
              if (_settings.containsKey(key) && value is bool) {
                _settings[key] = value;
              }
            });
          });
        }
      }
    } catch (e) {
      debugPrint('NotificationSettings: Error loading saved settings: $e');
    }
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_settingsPrefKey, jsonEncode(_settings));
    } catch (e) {
      debugPrint('NotificationSettings: Error saving settings: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: CustomAppBar(
        title: context.l10n.notificationSettings,
        titleStyle: AppTextStyles.headerTextstyle,
      ),
      body: _isCheckingPermission
          ? Center(
              child: CircularProgressIndicator(color: AppColors.primaryColor),
            )
          : (_hasPermission ? _buildSettingsList() : _buildPermissionRequest()),
      bottomNavigationBar: (!_isCheckingPermission && !_hasPermission)
          ? _buildBottomButton()
          : null,
    );
  }

  /// Screen 1: Shown when permission is NOT granted
  Widget _buildPermissionRequest() {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.activateNotificationsTo,
            style: AppTextStyles.bodyMedium21.copyWith(
              fontSize: 18.sp,
              color: AppColors.blackTextColor,
            ),
          ),
          SizedBox(height: 20.h),
          _buildCheckItem(context.l10n.notifItem1),
          SizedBox(height: 10.h),
          _buildCheckItem(context.l10n.notifItem2),
          SizedBox(height: 10.h),
          _buildCheckItem(context.l10n.notifItem3),
          SizedBox(height: 10.h),
          _buildCheckItem(context.l10n.notifItem4),
          SizedBox(height: 28.h),
          Text(
            context.l10n.notifDeactivateDesc,
            style: AppTextStyles.bodyMedium19.copyWith(
              color: AppColors.cardLightTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckItem(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(Icons.check_circle, color: AppColors.primaryColor, size: 18.sp),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyMedium19.copyWith(
              color: AppColors.blackColor,
            ),
          ),
        ),
      ],
    );
  }

  /// Screen 2: Shown when permission IS granted
  Widget _buildSettingsList() {
    final keys = _settings.keys.toList();

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: AppColors.borderOutlineColor, width: 1),
        ),
        child: Column(
          children: List.generate(keys.length, (index) {
            final key = keys[index];
            final val = _settings[key] ?? false;
            final isLast = index == keys.length - 1;
            return _buildToggleItem(key, val, isLast);
          }),
        ),
      ),
    );
  }

  Widget _buildToggleItem(String title, bool value, bool isLast) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  notificationSettingLabel(context.l10n, title),
                  style: AppTextStyles.headerText.copyWith(
                    fontSize: 16.sp,
                    color: AppColors.subtitleTextColor,
                  ),
                ),
              ),
              CupertinoSwitch(
                value: value,
                activeColor: AppColors.primaryColor,
                onChanged: (val) {
                  setState(() {
                    _settings[title] = val;
                    if (title == 'Push Notifications') {
                      if (!val) {
                        // Crucial Requirement: Unselecting Push Notifications turns off ALL switches
                        _settings.updateAll((key, _) => false);
                      } else {
                        // Turning Push Notifications on turns on default sub-switches
                        _settings['My Ads'] = true;
                        _settings['Messages'] = true;
                        _settings['Payments'] = true;
                      }
                    } else if (val) {
                      // If any individual sub-switch is turned on, ensure Push Notifications is ON
                      _settings['Push Notifications'] = true;
                    }
                  });
                  _saveSettings();
                },
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(height: 1, thickness: 1, color: AppColors.borderOutlineColor),
      ],
    );
  }

  /// Bottom button for Screen 1 to redirect to phone settings or request permission
  Widget _buildBottomButton() {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: SizedBox(
          width: double.infinity,
          height: 50.h,
          child: ElevatedButton(
            onPressed: () async {
              try {
                // 1. Attempt requesting permission via Firebase
                final settings = await FirebaseMessaging.instance
                    .requestPermission(alert: true, badge: true, sound: true);
                if (settings.authorizationStatus ==
                        AuthorizationStatus.authorized ||
                    settings.authorizationStatus ==
                        AuthorizationStatus.provisional) {
                  if (mounted) {
                    setState(() {
                      _hasPermission = true;
                    });
                  }
                  return;
                }
              } catch (_) {}

              // 2. If already denied or requires system toggle, open app settings
              await Geolocator.openAppSettings();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: Text(
              context.l10n.goToSettingsBtn,
              style: AppTextStyles.buttonText5.copyWith(
                fontSize: 15.sp,
                color: AppColors.whiteColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
