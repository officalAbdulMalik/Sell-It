import 'package:cell_it/core/widgets/auto_play_video_preview.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/configs/styles/app_layout.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_event.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/l10n/app_localizations.dart';
import 'package:cell_it/core/services/marketplace_analytics_service.dart';

class UniversalProductCard extends StatelessWidget {
  final String id;
  final String title;
  final String price;
  final String location;
  final String timeAgo;
  final String tag;
  final String imageUrl;
  final String? videoUrl;

  final dynamic rawItem;
  final String visibilityKeyPrefix;
  final bool requireAuthOnTap;
  final VoidCallback? onTap;

  /// Determines if the widget should constrain itself to the [AppLayout.adGridAspectRatio].
  /// Required when used inside an unconstrained horizontal list.
  final bool useAspectRatioConstraint;

  const UniversalProductCard({
    super.key,
    required this.id,
    required this.title,
    required this.price,
    required this.location,
    required this.timeAgo,
    required this.tag,
    required this.imageUrl,
    this.videoUrl,
    required this.rawItem,
    this.visibilityKeyPrefix = 'product-card-',
    this.requireAuthOnTap = false,
    this.useAspectRatioConstraint = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isTablet = Responsive.isTablet(context);
    Widget card = GestureDetector(
      onTap: () {
        if (onTap != null) {
          MarketplaceAnalyticsService().trackInteraction(id, 'click');
          if (requireAuthOnTap) {
            AuthGate.check(context, onTap!);
          } else {
            onTap!();
          }
        }
      },
      child: Container(
        width: isTablet ? 220.w : 173.w,
        height: isTablet ? 254.h : 241.h,
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1209101D),
              blurRadius: 24,
              spreadRadius: 0,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: isTablet ? 138.h : 130.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(22.r),
                    ),
                    child: (imageUrl.isEmpty || imageUrl == '""')
                        ? Image.asset(AppImages.notfound, fit: BoxFit.cover)
                        : (imageUrl.startsWith('http')
                              ? CachedNetworkImage(
                                  imageUrl: imageUrl,
                                  fit: BoxFit.cover,
                                  memCacheWidth: 400,
                                  memCacheHeight: 400,
                                  fadeInDuration: const Duration(
                                    milliseconds: 150,
                                  ),
                                  placeholder: (context, url) =>
                                      Container(color: AppColors.bgColor),
                                  errorWidget: (context, url, error) =>
                                      Image.asset(
                                        AppImages.notfound,
                                        fit: BoxFit.cover,
                                      ),
                                )
                              : Image.asset(imageUrl, fit: BoxFit.cover)),
                  ),
                  if (videoUrl != null && videoUrl!.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(22.r),
                      ),
                      child: AutoPlayVideoPreview(
                        videoUrl: videoUrl!,
                        visibilityKey: '$visibilityKeyPrefix$id',
                      ),
                    ),
                  Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: EdgeInsets.all(isTablet ? 8.sp : 10.sp),
                      child: BlocBuilder<FavoriteBloc, FavoriteState>(
                        builder: (context, favState) {
                          final isFav = favState.isFavorite(id);
                          return GestureDetector(
                            onTap: () => AuthGate.check(context, () {
                              context.read<FavoriteBloc>().add(
                                ToggleFavorite(id, optimisticItem: rawItem),
                              );
                              if (!isFav) {
                                MarketplaceAnalyticsService().trackInteraction(
                                  id,
                                  'save',
                                );
                              }
                            }),
                            child: Container(
                              width: isTablet ? 34.sp : 36.sp,
                              height: isTablet ? 34.sp : 36.sp,
                              decoration: const BoxDecoration(
                                color: AppColors.whiteColor,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isFav
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: isTablet ? 16.sp : 17.sp,
                                color: AppColors.stepperTextColor,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    left: isTablet ? 8.sp : 10.sp,
                    bottom: isTablet ? 8.sp : 10.sp,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 8.sp : 8.sp,
                        vertical: isTablet ? 4.sp : 4.sp,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.stepperTextColor,
                        borderRadius: BorderRadius.circular(999.r),
                      ),
                      child: Text(
                        tag.toUpperCase() == 'NEW'
                            ? AppLocalizations.of(context)!.conditionNew
                            : (tag.toUpperCase() == 'USED'
                                  ? AppLocalizations.of(context)!.conditionUsed
                                  : (tag.isEmpty
                                        ? AppLocalizations.of(
                                            context,
                                          )!.conditionUsed
                                        : tag.toUpperCase())),
                        style: AppTextStyles.title1.copyWith(
                          fontSize: isTablet ? 9.sp : 8.sp,
                          color: AppColors.whiteColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(10.w, 7.h, 10.w, 5.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      price,
                      style: AppTextStyles.title2.copyWith(
                        color: AppColors.blackTextColor,
                        fontSize: isTablet ? 14.sp : null,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2.h),
                    SizedBox(
                      height: isTablet ? 30.h : 28.h,
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.descriptions2.copyWith(
                          fontSize: isTablet ? 12.sp : null,
                          height: 1.15,
                        ),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Image.asset(
                          AppImages.locationIcon,
                          color: AppColors.cardLightTextColor,
                          height: isTablet ? 12.r : 13.r,
                        ),
                        SizedBox(width: 3.w),
                        Expanded(
                          child: Text(
                            location,
                            style: AppTextStyles.bodyMedium20.copyWith(
                              fontSize: isTablet ? 10.sp : 11.sp,
                              color: AppColors.cardLightTextColor,
                              height: 1.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      timeAgo.isNotEmpty
                          ? timeAgo
                          : AppLocalizations.of(context)!.justNow,
                      style: AppTextStyles.bodyMedium20.copyWith(
                        fontSize: isTablet ? 10.sp : 11.sp,
                        color: AppColors.cardLightTextColor,
                        height: 1.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (useAspectRatioConstraint) {
      return SizedBox(width: isTablet ? 220.w : 173.w, child: card);
    }
    return card;
  }
}
