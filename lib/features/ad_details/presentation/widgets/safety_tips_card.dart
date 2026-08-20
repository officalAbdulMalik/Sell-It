import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/widgets/bottom_sheets/report_ad_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/utils/auth_gate.dart';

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
    return Container(
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(AppImages.safetyTips, height: 10.sp, width: 10.sp),
              SizedBox(width: 4.sp),
              Text(
                'SAFETY TIPS',
                style: AppTextStyles.cardText2.copyWith(
                  fontSize: 9.sp,
                  color: AppColors.TabColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.sp),
          _buildTip('Meet in a safe, public place to inspect.'),
          SizedBox(height: 4.sp),
          _buildTip('Never go alone to meet a buyer / seller.'),
          SizedBox(height: 4.sp),
          _buildTip('Never pay without seeing the item first.'),
          SizedBox(height: 4.sp),
          _buildTip('Avoid wire transfers — use secure payment.'),
          if (showReportAd) ...[
            SizedBox(height: 10.sp),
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
                padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 8.sp),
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
                    Image.asset(AppImages.infos, height: 10.sp, width: 10.sp),
                    SizedBox(width: 6.sp),
                    Text(
                      'Report Ad',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 10.sp,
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

  Widget _buildTip(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 5.sp),
          child: Container(
            width: 3.sp,
            height: 3.sp,
            decoration: BoxDecoration(
              color: AppColors.TabColor,
              shape: BoxShape.circle,
            ),
          ),
        ),
        SizedBox(width: 8.sp),
        Expanded(child: Text(text, style: AppTextStyles.bodyMedium20)),
      ],
    );
  }
}
