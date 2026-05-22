import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NotificationsBottomSheet extends StatelessWidget {
  const NotificationsBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      child: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildSectionHeader('TODAY'),
                _buildNotificationItem(
                  iconType: _IconType.text,
                  iconText: 'AA',
                  iconColor: const Color(0xFF3B82F6),
                  iconBgColor: const Color(0xFFEFF6FF),
                  title: 'Ahmed Al-Farsi',
                  subtitle: 'Is this still available?',
                  time: '2m',
                  isUnread: true,
                  unreadColor: const Color(0xFF3B82F6),
                ),
                _buildDivider(),
                _buildNotificationItem(
                  iconType: _IconType.icon,
                  iconData: Icons.local_offer_outlined,
                  iconColor: const Color(0xFF10B981),
                  iconBgColor: const Color(0xFFECFDF5),
                  title: 'New Offer',
                  subtitle: 'Someone offered \$180 on your AirPods Pr',
                  time: '1h',
                  isUnread: true,
                  unreadColor: const Color(0xFF10B981),
                ),
                _buildDivider(),
                _buildNotificationItem(
                  iconType: _IconType.icon,
                  iconData: Icons.remove_red_eye_outlined,
                  iconColor: const Color(0xFFA855F7),
                  iconBgColor: const Color(0xFFFAF5FF),
                  title: 'Ad Getting Views',
                  subtitle: 'Your iPhone 14 Pro got 24 views today',
                  time: '3h',
                  isUnread: false,
                ),
                _buildSectionHeader('YESTERDAY'),
                _buildNotificationItem(
                  iconType: _IconType.icon,
                  iconData: Icons.check_circle_outline_rounded,
                  iconColor: const Color(0xFF10B981),
                  iconBgColor: const Color(0xFFECFDF5),
                  title: 'Ad Approved',
                  subtitle: 'Your Trek FX3 listing is now live',
                  time: '1d',
                  isUnread: false,
                ),
                _buildDivider(),
                _buildNotificationItem(
                  iconType: _IconType.text,
                  iconText: 'SK',
                  iconColor: const Color(0xFF3B82F6),
                  iconBgColor: const Color(0xFFEFF6FF),
                  title: 'Sara Khalid',
                  subtitle: 'Can you do \$350 for the camera?',
                  time: '1d',
                  isUnread: false,
                ),
                _buildDivider(),
                _buildNotificationItem(
                  iconType: _IconType.icon,
                  iconData: Icons.trending_up_rounded,
                  iconColor: const Color(0xFFF59E0B),
                  iconBgColor: const Color(0xFFFFFBEB),
                  title: 'Price Drop Alert',
                  subtitle: 'MacBook Pro M2 dropped to \$1,200',
                  time: '1d',
                  isUnread: false,
                ),
                _buildSectionHeader('EARLIER'),
                _buildNotificationItem(
                  iconType: _IconType.icon,
                  iconData: Icons.star_border_rounded,
                  iconColor: const Color(0xFFF59E0B),
                  iconBgColor: const Color(0xFFFFFBEB),
                  title: 'Boost Your Ad',
                  subtitle: 'Get 5× more views with a Featured listing',
                  time: '3d',
                  isUnread: false,
                ),
                _buildDivider(),
                _buildNotificationItem(
                  iconType: _IconType.icon,
                  iconData: Icons.error_outline_rounded,
                  iconColor: const Color(0xFF64748B),
                  iconBgColor: const Color(0xFFF8FAFC),
                  title: 'Account Verified',
                  subtitle: 'Your phone number has been verified',
                  time: '1w',
                  isUnread: false,
                ),
                SizedBox(height: 30.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
      child: Column(
        children: [
          Container(
            width: 40.w,
            height: 4.h,
            margin: EdgeInsets.only(bottom: 16.h),
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.titleTextColor,
                      size: 24.sp,
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Text(
                    'Notifications',
                    style: AppTextStyles.title2.copyWith(fontSize: 18.sp),
                  ),
                  SizedBox(width: 8.w),
                  Container(
                    width: 20.w,
                    height: 20.w,
                    decoration: const BoxDecoration(
                      color: AppColors.redColor,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '2',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.whiteColor,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                'Mark all read',
                style: AppTextStyles.buttonText.copyWith(
                  color: AppColors.primaryColor,
                  fontSize: 14.sp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF8FAFC),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 12.sp,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF94A3B8),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: EdgeInsets.only(left: 80.w),
      child: Divider(height: 1, thickness: 1, color: const Color(0xFFF1F5F9)),
    );
  }

  Widget _buildNotificationItem({
    required _IconType iconType,
    String? iconText,
    IconData? iconData,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String subtitle,
    required String time,
    required bool isUnread,
    Color? unreadColor,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: iconType == _IconType.text
                ? Text(
                    iconText!,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: iconColor,
                    ),
                  )
                : Icon(iconData, color: iconColor, size: 22.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 4.h),
                Text(
                  title,
                  style: AppTextStyles.title2.copyWith(fontSize: 15.sp),
                ),
                SizedBox(height: 4.h),
                Text(
                  subtitle,
                  style: AppTextStyles.description.copyWith(
                    fontSize: 13.sp,
                    color: const Color(0xFF64748B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(height: 6.h),
              Text(
                time,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF94A3B8),
                ),
              ),
              if (isUnread) ...[
                SizedBox(height: 8.h),
                Container(
                  width: 8.w,
                  height: 8.w,
                  decoration: BoxDecoration(
                    color: unreadColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

enum _IconType { text, icon }
