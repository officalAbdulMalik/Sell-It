import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class SellerProfileCard extends StatelessWidget {
  final String userName;
  final String memberSince;
  final int listingCount;
  final bool isLive;
  final VoidCallback? onTap;

  const SellerProfileCard({
    super.key,
    required this.userName,
    this.memberSince = 'Jan 2022', // Default fallback
    this.listingCount = 47, // Default fallback
    this.isLive = false,
    this.onTap,
  });

  String _getInitials(String name) {
    if (name.isEmpty) return 'U';
    List<String> names = name.trim().split(' ');
    if (names.length > 1) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }

  String get _formattedMemberSince {
    try {
      final date = DateTime.parse(memberSince);
      return DateFormat('MMM yyyy').format(date);
    } catch (e) {
      return memberSince;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    final String displayName = userName.isNotEmpty
        ? userName
        : context.l10n.unknownUser;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(isTablet ? 16.sp : 16.sp),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Stack(
              children: [
                Container(
                  width: isTablet ? 48.sp : 48.sp,
                  height: isTablet ? 48.sp : 48.sp,
                  decoration: BoxDecoration(
                    color: AppColors.stepperTextColor, // Indigo blue
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _getInitials(displayName),
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: isTablet ? 16.sp : 14.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.whiteColor,
                    ),
                  ),
                ),
                if (isLive)
                  Positioned(
                    right: -2.sp,
                    bottom: -2.sp,
                    child: Container(
                      width: isTablet ? 14.sp : 14.sp,
                      height: isTablet ? 14.sp : 14.sp,
                      decoration: BoxDecoration(
                        color: AppColors.activeStatusColor, // Green dot
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.whiteColor,
                          width: 2.sp,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(width: isTablet ? 14.sp : 16.sp),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: AppTextStyles.title3.copyWith(
                      fontSize: isTablet ? 15.sp : null,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: isTablet ? 4.sp : 4.sp),
                  Text(
                    context.l10n.memberSinceDotListings(
                      _formattedMemberSince,
                      listingCount,
                    ),
                    style: AppTextStyles.bodyMedium20.copyWith(
                      fontSize: isTablet ? 12.sp : null,
                      color: AppColors.cardLightTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
