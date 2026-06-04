import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';

class AdPreviewOverviewTab extends StatefulWidget {
  final AnalyzeVideoResponseModel data;

  const AdPreviewOverviewTab({super.key, required this.data});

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
            widget.data.description.isNotEmpty ? widget.data.description : 'No description available.',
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
