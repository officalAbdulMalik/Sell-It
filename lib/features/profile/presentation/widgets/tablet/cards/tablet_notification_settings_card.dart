import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/features/profile/presentation/widgets/tablet/tablet_right_header.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TabletNotificationSettingsCard extends StatefulWidget {
  final VoidCallback? onBack;

  const TabletNotificationSettingsCard({super.key, this.onBack});

  @override
  State<TabletNotificationSettingsCard> createState() =>
      _TabletNotificationSettingsCardState();
}

class _TabletNotificationSettingsCardState
    extends State<TabletNotificationSettingsCard> {
  final Map<String, bool> _notificationSettings = {
    'Push Notifications': true,
    'My Ads': true,
    'Messages': true,
    'Payments': true,
    'Promotions & Offers': false,
    'Activity': false,
    'Security Alerts': false,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TabletRightHeader(
          title: 'Notifications Settings',
          subtitle: 'Manage what notifications you receive',
          onBack: widget.onBack,
        ),
        SizedBox(height: 24.sp),
        Container(
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: AppColors.borderOutlineColor),
          ),
          child: Column(
            children: _notificationSettings.entries.map((entry) {
              return ListTile(
                title: Text(
                  entry.key,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                trailing: CupertinoSwitch(
                  value: entry.value,
                  activeTrackColor: AppColors.primaryColor,
                  onChanged: (val) {
                    setState(() {
                      _notificationSettings[entry.key] = val;
                    });
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
