import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/ad_details/data/models/ad_details_model.dart';

class AdDescription extends StatefulWidget {
  final AdDetailsModel? data;

  const AdDescription({super.key, this.data});

  @override
  State<AdDescription> createState() => _AdDescriptionState();
}

class _AdDescriptionState extends State<AdDescription> {
  bool _isExpanded = false;
  static const int _charLimit = 150;

  @override
  Widget build(BuildContext context) {
    final description = widget.data?.description ?? '';
    final bool isLong = description.length > _charLimit;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 5.sp),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Description',
            style: AppTextStyles.title2.copyWith(
              fontSize: 13.sp,
              color: AppColors.blackTextColor,
            ),
          ),
          SizedBox(height: 7.sp),
          Text(
            _isExpanded || !isLong
                ? description
                : '${description.substring(0, _charLimit)}...',
            style: AppTextStyles.bodyMedium19,
          ),
          if (isLong) ...[
            SizedBox(height: 12.sp),
            GestureDetector(
              onTap: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: [
                  Text(
                    _isExpanded ? 'Read less' : 'Read more',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.stepperTextColor,
                    ),
                  ),
                  Icon(
                    _isExpanded ? Icons.expand_less_rounded : Icons.chevron_right_rounded,
                    color: AppColors.stepperTextColor,
                    size: 19.sp,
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
