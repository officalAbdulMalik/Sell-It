import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class AdPreviewOverviewTab extends StatefulWidget {
  final BuybackAnalyzeResponseModel data;

  const AdPreviewOverviewTab({super.key, required this.data});

  @override
  State<AdPreviewOverviewTab> createState() => _AdPreviewOverviewTabState();
}

class _AdPreviewOverviewTabState extends State<AdPreviewOverviewTab> {
  bool _isExpanded = false;
  static const int _charLimit = 150;

  @override
  Widget build(BuildContext context) {
    final description = widget.data.description.isNotEmpty
        ? widget.data.description
        : context.l10n.noDescriptionAvailable;
    final bool isLong = description.length > _charLimit;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.description, style: AppTextStyles.title4),
          SizedBox(height: 12.sp),
          Text(
            _isExpanded || !isLong
                ? description
                : description.substring(0, _charLimit).trimRight(),
            style: AppTextStyles.bodyMedium19,
          ),
          if (isLong) ...[
            SizedBox(height: 8.sp),
            GestureDetector(
              onTap: () => setState(() => _isExpanded = !_isExpanded),
              behavior: HitTestBehavior.opaque,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _isExpanded ? context.l10n.readLess : context.l10n.readMore,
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
        ],
      ),
    );
  }
}
