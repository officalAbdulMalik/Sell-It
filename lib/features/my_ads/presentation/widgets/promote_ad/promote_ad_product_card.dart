import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// Ad product card shown at the top of the Promote Ad screen.
///
/// Figma specs:
///   Width 358 | Height 101 | Radius 20 | bg #FFFFFF | shadow y2 blur10 7%
///   Padding: left 14, right 14, top 11, bottom 11
///   Image: fills left side entirely (radius 10)
///   Title: PlusJakartaSans 700 13sp #1C1917
///   Price: PlusJakartaSans 700 13sp #4C6FFF  (ad.price already contains "Rs")
///   Category: light-blue pill
///   Stats row: 4 icons 13×13 with label text
class PromoteAdProductCard extends StatelessWidget {
  final MyAdModel ad;

  const PromoteAdProductCard({super.key, required this.ad});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.sp, vertical: 11.sp),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.blackColor.withValues(alpha: 0.07),
            blurRadius: 10,
            spreadRadius: 0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Ad image — stretches to full card content height ───────────
            ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: ad.imageUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: ad.imageUrl,
                      width: 62.sp,
                      height: 62.sp,
                      fit: BoxFit.cover,
                      fadeInDuration: Duration.zero,
                      fadeOutDuration: Duration.zero,
                      placeholderFadeInDuration: Duration.zero,
                      errorWidget: (context, url, error) => _Placeholder(),
                    )
                  : _Placeholder(),
            ),
            SizedBox(width: 10.sp),
            // ── Text + stats ───────────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  // Title
                  Text(
                    ad.title,
                    style: AppTextStyles.title4.copyWith(
                      color: const Color(0xFF1C1917),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.sp),
                  // Price + Category badge
                  Row(
                    children: [
                      Text(
                        // ad.price already includes "Rs" prefix from API
                        ad.price,
                        style: AppTextStyles.title4.copyWith(
                          fontSize: 13.sp,
                          color: AppColors.primaryColor,
                        ),
                      ),
                      SizedBox(width: 4.sp),
                      _CategoryBadge(label: ad.category),
                    ],
                  ),
                  // Stats row — pushed to bottom via spaceBetween
                  Padding(
                    padding: EdgeInsets.only(top: 6.sp),
                    child: Row(
                      children: [
                        _StatChip(
                          imagePath: AppImages.eyeGrey,
                          value: _fmt(ad.views),
                        ),
                        SizedBox(width: 10.sp),
                        _StatChip(
                          imagePath: AppImages.saveGrey,
                          value: _fmt(ad.likes),
                        ),
                        SizedBox(width: 10.sp),
                        _StatChip(
                          imagePath: AppImages.chatGrey,
                          value: _fmt(ad.comments),
                        ),
                        SizedBox(width: 10.sp),
                        _StatChip(
                          imagePath: AppImages.downloadGrey,
                          value: _fmt(ad.shares),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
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
    return Container(
      width: 72.sp,
      decoration: BoxDecoration(
        color: AppColors.borderOutlineColor,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Icon(
        Icons.image_outlined,
        color: AppColors.cardLightTextColor,
        size: 28.sp,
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
    return Container(
      height: 16.sp,
      padding: EdgeInsets.symmetric(horizontal: 8.sp),
      decoration: BoxDecoration(
        color: AppColors.colorWith10Opacity,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(
        label,
        style: AppTextStyles.cardText3.copyWith(color: AppColors.primaryColor),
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(imagePath, width: 13.sp, height: 13.sp),
        SizedBox(width: 2.sp),
        Text(
          value,
          style: AppTextStyles.bodyMedium20.copyWith(
            fontSize: 11.sp,
            color: AppColors.blackColor,
          ),
        ),
      ],
    );
  }
}
