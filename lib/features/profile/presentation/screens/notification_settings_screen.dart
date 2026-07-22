import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  final Map<String, bool> _settings = {
    'Push Notifications': true,
    'My Ads': true,
    'Messages': true,
    'Payments': true,
    'Promotions & Offers': false,
    'Activity': false,
    'Security Alerts': false,
  };

  bool _hasPermission =
      false; // TODO: Initialize this based on actual notification permission status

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
          'Notifications Settings',
          style: AppTextStyles.labelText1.copyWith(
            color: AppColors.blackTextColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 100.h),
        child: _hasPermission
            ? _buildSettingsList()
            : _buildPermissionRequest(),
      ),
      bottomNavigationBar: _hasPermission ? null : _buildBottomButton(),
    );
  }

  Widget _buildPermissionRequest() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Activate notifications to:',
          style: AppTextStyles.headerText.copyWith(
            color: AppColors.blackTextColor,
          ),
        ),
        SizedBox(height: 10.h),
        _buildCheckItem('Close deals, whether you sell or buy'),
        _buildCheckItem('Get updates about you ads'),
        _buildCheckItem('New ads in your search'),
        _buildCheckItem('Get profile and status updates'),
        SizedBox(height: 20.h),
        Text(
          'You can always deactivate them in your device settings',
          style: AppTextStyles.bodyMedium19.copyWith(
            fontSize: 12.sp,
            color: AppColors.cardLightTextColor,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsList() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.borderOutlineColor),
      ),
      child: Column(
        children: _settings.entries
            .map((e) => _buildToggleItem(e.key, e.value))
            .toList(),
      ),
    );
  }

  Widget _buildBottomButton() {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 16.w,
          right: 16.w,
          top: 16.h,
          bottom: 96.h, // Extra space for persistent bottom bar
        ),
        child: ButtonComponent(
          text: 'Go to Settings',
          showIconLeft: false,
          showIcon: false,
          borderRadius: 12.r,
          height: 52.h,
          onPressed: () {
            Geolocator.openAppSettings();
          },
        ),
      ),
    );
  }

  Widget _buildCheckItem(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        children: [
          Icon(
            Icons.check_circle,
            color: AppColors.stepperTextColor,
            size: 16.sp,
          ),
          SizedBox(width: 6.w),
          Text(
            text,
            style: AppTextStyles.bodyMedium19.copyWith(
              color: AppColors.blackColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleItem(String title, bool value) {
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
          title: Text(
            title,
            style: AppTextStyles.title2.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.subtitleTextColor,
            ),
          ),
          trailing: CupertinoSwitch(
            value: value,
            activeColor: AppColors.stepperTextColor,
            onChanged: (val) {
              setState(() {
                _settings[title] = val;
                if (title == 'Push Notifications' && !val) {
                  _settings.updateAll((key, value) => false);
                }
              });
            },
          ),
        ),
        if (title != _settings.keys.last)
          Divider(
            height: 1,
            color: AppColors.borderOutlineColor,
            indent: 16.w,
            endIndent: 16.w,
          ),
      ],
    );
  }
}
