import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/widgets/auto_play_video_preview.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/home/presentation/pages/feed_ad_detail_screen.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_event.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/l10n/app_localizations.dart';

/// A compact horizontal card used in "Recently Viewed" and "Popular Products"
/// horizontal scroll lists.
class FeedProductCard extends StatelessWidget {
  final FeedItemModel item;
  final VoidCallback? onTap;
  final String visibilityKeyPrefix;

  const FeedProductCard({
    super.key,
    required this.item,
    this.onTap,
    this.visibilityKeyPrefix = 'feed-card-',
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap:
          onTap ??
          () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(
              builder: (_) =>
                  FeedAdDetailScreen(id: item.id, previewItem: item),
            ),
          ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.41,
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.blackTextColor.withValues(alpha: 0.06),
              blurRadius: 24,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image with Badges ──────────────────────────────────────────
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(18.r),
                  ),
                  child: SizedBox(
                    height: Responsive.isTablet(context) ? 188.h : 130.h,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        item.firstImage.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: item.firstImage,
                                fit: BoxFit.cover,
                                fadeInDuration: Duration.zero,
                                fadeOutDuration: Duration.zero,
                                placeholderFadeInDuration: Duration.zero,
                                errorWidget: (context, url, error) =>
                                    _placeholder(),
                              )
                            : _placeholder(),
                        if (item.videoUrl != null && item.videoUrl!.isNotEmpty)
                          AutoPlayVideoPreview(
                            videoUrl: item.videoUrl!,
                            visibilityKey: '$visibilityKeyPrefix${item.id}',
                          ),
                      ],
                    ),
                  ),
                ),
                // Favorite Icon
                Positioned(
                  top: 13.h,
                  right: 10.w,
                  child: BlocBuilder<FavoriteBloc, FavoriteState>(
                    builder: (context, favState) {
                      final isFav = favState.isFavorite(item.id);
                      return GestureDetector(
                        onTap: () {
                          AuthGate.check(context, () {
                            context.read<FavoriteBloc>().add(
                              ToggleFavorite(item.id, optimisticItem: item),
                            );
                          });
                        },
                        child: Container(
                          height: 36.h,
                          width: 36.w,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isFav
                                ? AppColors.stepperTextColor
                                : AppColors.stepperTextColor,
                            size: 18.sp,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Condition Badge (NEW / USED)
                Positioned(
                  bottom: 6.h,
                  left: 7.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Responsive.isTablet(context) ? 16.5 : 8.5.w,
                      vertical: Responsive.isTablet(context) ? 6 : 4.5.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.stepperTextColor,
                      borderRadius: BorderRadius.circular(999.r),
                    ),
                    child: Text(
                      item.aiAnalysis.detectedCondition.isNotEmpty
                          ? (item.aiAnalysis.detectedCondition.toUpperCase() ==
                                    'NEW'
                                ? AppLocalizations.of(context)!.conditionNew
                                : AppLocalizations.of(context)!.conditionUsed)
                          : AppLocalizations.of(context)!.conditionUsed,
                      style: AppTextStyles.buttonText.copyWith(
                        fontSize: Responsive.isTablet(context) ? 10 : 8.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // ── Info ───────────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 7.h, 16.w, 0.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.displayPrice,
                    style: AppTextStyles.title2.copyWith(
                      color: AppColors.blackTextColor,
                      fontSize: Responsive.isTablet(context) ? 22 : 16.sp,
                    ),
                  ),
                  SizedBox(height: Responsive.isTablet(context) ? 5 : 2.h),
                  Text(
                    item.displayTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.descriptions2.copyWith(
                      fontSize: Responsive.isTablet(context) ? 15.sp : 12,
                      color: AppColors.blackTextColor,
                    ),
                  ),
                  SizedBox(height: Responsive.isTablet(context) ? 22 : 6.h),
                  Row(
                    children: [
                      Image.asset(
                        AppImages.greylocation,
                        height: 12.h,
                        width: 12.w,
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: Text(
                          item.location,

                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyMedium19.copyWith(
                            fontSize: Responsive.isTablet(context)
                                ? 12.5.sp
                                : 11.6.sp,
                            color: AppColors.cardLightTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    item.timeAgo.isNotEmpty
                        ? item.timeAgo
                        : AppLocalizations.of(context)!.justNow,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMedium19.copyWith(
                      fontSize: Responsive.isTablet(context)
                          ? 12.5.sp
                          : 11.6.sp,
                      color: AppColors.cardLightTextColor,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 9.h),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
    color: AppColors.borderOutlineColor,
    child: Center(
      child: Icon(
        Icons.image_outlined,
        color: AppColors.cardLightTextColor,
        size: 32.sp,
      ),
    ),
  );
}
