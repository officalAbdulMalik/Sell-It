import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/seller_profile_card.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/safety_tips_card.dart';
import 'package:intl/intl.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class OverviewTab extends StatelessWidget {
  final MyAdModel ad;
  final MyAdDetailResponseModel? detailResponse;
  const OverviewTab({super.key, required this.ad, this.detailResponse});

  String _formatDate(String? isoString) {
    if (isoString == null || isoString.isEmpty)
      return DateFormat('MMM yyyy').format(DateTime(2022));
    try {
      return DateFormat('MMM yyyy').format(DateTime.parse(isoString));
    } catch (_) {
      return DateFormat('MMM yyyy').format(DateTime(2022));
    }
  }

  @override
  Widget build(BuildContext context) {
    final description = detailResponse?.data?.aiAnalysis.description ?? '';

    return Padding(
      padding: EdgeInsets.all(16.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DescriptionCard(
            description: description.isNotEmpty
                ? description
                : context.l10n.noDescriptionProvided,
          ),
          ...[
            SizedBox(height: 16.sp),
            SellerProfileCard(
              userName:
                  detailResponse?.data?.user?.name ?? context.l10n.unknownUser,
              memberSince: _formatDate(detailResponse?.data?.user?.createdAt),
              listingCount: detailResponse?.data?.user?.adsCount ?? 0,
            ),
            SizedBox(height: 16.sp),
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
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.description,
            style: AppTextStyles.title2.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.blackTextColor,
            ),
          ),
          SizedBox(height: 12.sp),
          Text(
            _isExpanded || !isLong
                ? widget.description
                : widget.description.substring(0, _charLimit).trimRight(),
            style: AppTextStyles.descriptions.copyWith(
              color: AppColors.subtitleTextColor,
              height: 1.6,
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
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.stepperTextColor,
                    ),
                  ),
                  Icon(
                    _isExpanded
                        ? Icons.expand_less_rounded
                        : Icons.chevron_right_rounded,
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
