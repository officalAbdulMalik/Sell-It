import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/ad_details/data/models/ad_details_model.dart';

import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/localization/app_locale.dart';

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
    final isTablet = Responsive.isTablet(context);
    final description = widget.data?.description ?? '';
    final bool isLong = description.length > _charLimit;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 20.sp : 16.sp,
        vertical: isTablet ? 14.sp : 10.sp,
      ),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.description,
            style: AppTextStyles.title2.copyWith(
              fontSize: isTablet ? 16.sp : 13.sp,
              color: AppColors.blackTextColor,
            ),
          ),
          SizedBox(height: isTablet ? 10.sp : 7.sp),
          Text(
            _isExpanded || !isLong
                ? description
                : '${description.substring(0, _charLimit)}...',
            style: AppTextStyles.bodyMedium19.copyWith(
              fontSize: isTablet ? 13.sp : null,
              height: 1.4,
            ),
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
                    _isExpanded ? context.l10n.readLess : context.l10n.readMore,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: isTablet ? 13.sp : 11.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.stepperTextColor,
                    ),
                  ),
                  Icon(
                    _isExpanded
                        ? Icons.expand_less_rounded
                        : Icons.chevron_right_rounded,
                    color: AppColors.stepperTextColor,
                    size: isTablet ? 20.sp : 19.sp,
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
