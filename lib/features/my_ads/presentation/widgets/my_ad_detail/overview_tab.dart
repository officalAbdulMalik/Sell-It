import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/seller_profile_card.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/safety_tips_card.dart';

class OverviewTab extends StatelessWidget {
  final MyAdModel ad;
  final MyAdDetailResponseModel? detailResponse;
  const OverviewTab({super.key, required this.ad, this.detailResponse});

  String _formatDate(String? isoString) {
    if (isoString == null || isoString.isEmpty) return 'Jan 2022';
    try {
      final date = DateTime.parse(isoString);
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return 'Jan 2022';
    }
  }

  @override
  Widget build(BuildContext context) {
    final description = detailResponse?.data?.aiAnalysis.description ?? '';

    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DescriptionCard(
            description: description.isNotEmpty
                ? description
                : 'No description provided.',
          ),
          if (!Responsive.isTablet(context)) ...[
            SizedBox(height: 16.h),
            SellerProfileCard(
              userName: detailResponse?.data?.user?.name ?? 'Unknown User',
              memberSince: _formatDate(detailResponse?.data?.user?.createdAt),
              listingCount: detailResponse?.data?.user?.adsCount ?? 0,
            ),
            SizedBox(height: 16.h),
            SafetyTipsCard(
              reportedUserId: detailResponse?.data?.user?.id ?? '',
              showReportAd: false,
            ),
          ],
        ],
      ),
    );
  }
}

class _DescriptionCard extends StatefulWidget {
  final String description;

  const _DescriptionCard({required this.description});

  @override
  State<_DescriptionCard> createState() => _DescriptionCardState();
}

class _DescriptionCardState extends State<_DescriptionCard> {
  bool _isExpanded = false;
  static const int _charLimit = 150;

  @override
  Widget build(BuildContext context) {
    final bool isLong = widget.description.length > _charLimit;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Description',
            style: AppTextStyles.title2.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.blackTextColor,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            _isExpanded || !isLong
                ? widget.description
                : '${widget.description.substring(0, _charLimit)}...',
            style: AppTextStyles.descriptions.copyWith(
              color: AppColors.subtitleTextColor,
              height: 1.6,
            ),
          ),
          if (isLong) ...[
            SizedBox(height: 12.h),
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
                      fontSize: 14.sp,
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
