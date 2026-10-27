import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/widgets/bottom_sheets/report_ad_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/utils/auth_gate.dart';

import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class SafetyTipsCard extends StatelessWidget {
  final String reportedUserId;
  final bool showReportAd;

  const SafetyTipsCard({
    super.key,
    required this.reportedUserId,
    this.showReportAd = true,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    return Container(
      padding: EdgeInsets.all(isTablet ? 20.sp : 16.sp),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                AppImages.safetyTips,
                height: isTablet ? 16.sp : 10.sp,
                width: isTablet ? 16.sp : 10.sp,
              ),
              SizedBox(width: 6.sp),
              Text(
                context.l10n.safetyTipsTitle,
                style: AppTextStyles.cardText2.copyWith(
                  fontSize: isTablet ? 12.sp : 9.sp,
                  color: AppColors.TabColor,
                ),
              ),
            ],
          ),
          SizedBox(height: isTablet ? 8.sp : 4.sp),
          _buildTip(context.l10n.safetyTip1, isTablet),
          SizedBox(height: isTablet ? 6.sp : 4.sp),
          _buildTip(context.l10n.safetyTip2, isTablet),
          SizedBox(height: isTablet ? 6.sp : 4.sp),
          _buildTip(context.l10n.safetyTip3, isTablet),
          SizedBox(height: isTablet ? 6.sp : 4.sp),
          _buildTip(context.l10n.safetyTip4, isTablet),
          if (showReportAd) ...[
            SizedBox(height: isTablet ? 14.sp : 10.sp),
            GestureDetector(
              onTap: () {
                AuthGate.check(context, () {
                  AppBottomSheet.show(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) =>
                        ReportAdBottomSheet(reportedUserId: reportedUserId),
                  );
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 16.sp : 12.sp,
                  vertical: isTablet ? 10.sp : 8.sp,
                ),
                decoration: BoxDecoration(
                  color: AppColors.reportTextColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: AppColors.reportTextColor.withValues(alpha: 0.10),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      AppImages.infos,
                      height: isTablet ? 14.sp : 10.sp,
                      width: isTablet ? 14.sp : 10.sp,
                    ),
                    SizedBox(width: 6.sp),
                    Text(
                      context.l10n.reportAd,
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: isTablet ? 13.sp : 10.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.reportTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTip(String text, bool isTablet) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: isTablet ? 7.sp : 5.sp),
          child: Container(
            width: isTablet ? 5.sp : 3.sp,
            height: isTablet ? 5.sp : 3.sp,
            decoration: BoxDecoration(
              color: AppColors.TabColor,
              shape: BoxShape.circle,
            ),
          ),
        ),
        SizedBox(width: 8.sp),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyMedium20.copyWith(
              fontSize: isTablet ? 13.sp : null,
            ),
          ),
        ),
      ],
    );
  }
}
