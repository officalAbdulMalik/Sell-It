import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdPreviewOverviewTab extends StatefulWidget {
  const AdPreviewOverviewTab({super.key});

  @override
  State<AdPreviewOverviewTab> createState() => _AdPreviewOverviewTabState();
}

class _AdPreviewOverviewTabState extends State<AdPreviewOverviewTab> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Description', style: AppTextStyles.title4),
          SizedBox(height: 12.h),
          Text(
            'Selling my personal MacBook Pro 16" with M3 Pro chip — purchased directly from Apple in December 2023. My daily driver for video editing and software development, performing flawlessly. The laptop has been kept in a pristine condition with no scratches or dents. It comes with the original charger and original packaging.',
            maxLines: _isExpanded ? null : 2,
            overflow: _isExpanded ? null : TextOverflow.ellipsis,
            style: AppTextStyles.bodyMedium19,
          ),
          SizedBox(height: 8.h),
          GestureDetector(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _isExpanded ? 'Show less' : 'Read more',
                  style: AppTextStyles.description1.copyWith(
                    color: AppColors.stepperTextColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Icon(
                  _isExpanded ? Icons.expand_less : Icons.chevron_right,
                  color: AppColors.stepperTextColor,
                  size: 16.sp,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
