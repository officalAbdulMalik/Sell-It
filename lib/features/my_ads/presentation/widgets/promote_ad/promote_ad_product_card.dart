import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/core/utils/image_cache_key.dart';

import 'package:cell_it/core/utils/responsive.dart';

/// Ad product card shown at the top of the Promote Ad screen.
class PromoteAdProductCard extends StatelessWidget {
  final MyAdModel ad;

  const PromoteAdProductCard({super.key, required this.ad});

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 16.sp : 14.sp,
        vertical: isTablet ? 14.sp : 11.sp,
      ),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(isTablet ? 16.r : 20.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.blackColor.withValues(alpha: 0.07),
            blurRadius: 10,
            spreadRadius: 0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // ── Ad image ───────────────────────────────────────────────────────
          ClipRRect(
            borderRadius: BorderRadius.circular(isTablet ? 12.r : 10.r),
            child: ad.imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: ad.imageUrl,
                    cacheKey: imageCacheKey(ad.imageUrl),
                    width: isTablet ? 72.sp : 62.sp,
                    height: isTablet ? 72.sp : 62.sp,
                    fit: BoxFit.cover,
                    fadeInDuration: Duration.zero,
                    fadeOutDuration: Duration.zero,
                    placeholderFadeInDuration: Duration.zero,
                    errorWidget: (context, url, error) => _Placeholder(),
                  )
                : _Placeholder(),
          ),
          SizedBox(width: isTablet ? 14.sp : 10.sp),
          // ── Title & Price + Category ───────────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Title
                Text(
                  ad.title,
                  style: AppTextStyles.title4.copyWith(
                    color: const Color(0xFF1C1917),
                    fontSize: isTablet ? 15.sp : 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: isTablet ? 6.sp : 4.sp),
                // Price + Category badge
                Row(
                  children: [
                    Text(
                      ad.price,
                      style: AppTextStyles.title4.copyWith(
                        fontSize: isTablet ? 15.sp : 13.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryColor,
                      ),
                    ),
                    SizedBox(width: 6.sp),
                    _CategoryBadge(label: ad.category),
                  ],
                ),
                if (!isTablet) ...[
                  SizedBox(height: 6.sp),
                  _buildStatsRow(isTablet),
                ],
              ],
            ),
          ),
          if (isTablet) ...[
            SizedBox(width: 16.sp),
            _buildStatsRow(isTablet),
          ],
        ],
      ),
    );
  }

  Widget _buildStatsRow(bool isTablet) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StatChip(
          imagePath: AppImages.eyeGrey,
          value: _fmt(ad.views),
        ),
        SizedBox(width: isTablet ? 12.sp : 10.sp),
        _StatChip(
          imagePath: AppImages.saveGrey,
          value: _fmt(ad.likes),
        ),
        SizedBox(width: isTablet ? 12.sp : 10.sp),
        _StatChip(
          imagePath: AppImages.chatGrey,
          value: _fmt(ad.comments),
        ),
        SizedBox(width: isTablet ? 12.sp : 10.sp),
        _StatChip(
          imagePath: AppImages.downloadGrey,
          value: _fmt(ad.shares),
        ),
      ],
    );
  }

  static String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return n.toString();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _Placeholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    return Container(
      width: isTablet ? 72.sp : 62.sp,
      height: isTablet ? 72.sp : 62.sp,
      decoration: BoxDecoration(
        color: AppColors.borderOutlineColor,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Icon(
        Icons.image_outlined,
        color: AppColors.cardLightTextColor,
        size: isTablet ? 32.sp : 28.sp,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _CategoryBadge extends StatelessWidget {
  final String label;
  const _CategoryBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    return Container(
      height: isTablet ? 20.sp : 16.sp,
      padding: EdgeInsets.symmetric(horizontal: isTablet ? 8.sp : 8.sp),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.colorWith10Opacity,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(
        label,
        style: AppTextStyles.cardText3.copyWith(
          color: AppColors.primaryColor,
          fontSize: isTablet ? 11.sp : 10.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _StatChip extends StatelessWidget {
  final String imagePath;
  final String value;

  const _StatChip({required this.imagePath, required this.value});

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          imagePath,
          width: isTablet ? 15.sp : 13.sp,
          height: isTablet ? 15.sp : 13.sp,
        ),
        SizedBox(width: 4.sp),
        Text(
          value,
          style: AppTextStyles.bodyMedium20.copyWith(
            fontSize: isTablet ? 12.sp : 11.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.blackColor,
          ),
        ),
      ],
    );
  }
}
