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
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  FeedAdDetailScreen(id: item.id, previewItem: item),
            ),
          ),
      child: Container(
        width: 142.w,
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(18.r),
          boxShadow: const [
            BoxShadow(
              color: Color(0x120D1018),
              blurRadius: 20,
              offset: Offset(0, 6),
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
                    height: 120.h,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        item.firstImage.isNotEmpty
                            ? Image.network(
                                item.firstImage,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _placeholder(),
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
                  top: 8.h,
                  right: 8.w,
                  child: BlocBuilder<FavoriteBloc, FavoriteState>(
                    builder: (context, favState) {
                      final isFav = favState.isFavorite(item.id);
                      return GestureDetector(
                        onTap: () {
                          AuthGate.check(context, () {
                            context.read<FavoriteBloc>().add(
                              ToggleFavorite(item.id),
                            );
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.all(6.w),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isFav
                                ? AppColors.stepperTextColor
                                : AppColors.stepperTextColor,
                            size: 14.sp,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Condition Badge (NEW / USED)
                Positioned(
                  bottom: 8.h,
                  left: 8.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.stepperTextColor,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      item.aiAnalysis.detectedCondition.isNotEmpty
                          ? item.aiAnalysis.detectedCondition.toUpperCase()
                          : 'USED',
                      style: AppTextStyles.buttonText.copyWith(
                        fontSize: 9.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // ── Info ───────────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(10.w, 8.h, 10.w, 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.displayPrice,
                    style: AppTextStyles.title2.copyWith(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.titleTextColor,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    item.displayTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.descriptions.copyWith(
                      fontSize: 11.sp,
                      color: AppColors.cardLightTextColor,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Icon(
                        Icons.person_outline,
                        size: 11.sp,
                        color: AppColors.cardLightTextColor,
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: Text(
                          item.user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.descriptions.copyWith(
                            fontSize: 10.sp,
                            color: AppColors.cardLightTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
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
