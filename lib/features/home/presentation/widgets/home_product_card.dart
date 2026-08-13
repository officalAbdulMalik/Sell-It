import 'package:cell_it/core/widgets/auto_play_video_preview.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/features/ad_details/presentation/pages/ad_details_screen.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_event.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/l10n/app_localizations.dart';

class HomeProductCard extends StatelessWidget {
  final HomeProductData product;
  final String visibilityKeyPrefix;
  final bool requireAuthOnTap;

  const HomeProductCard({
    super.key,
    required this.product,
    this.visibilityKeyPrefix = 'product-card-',
    this.requireAuthOnTap = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        void navigate() {
          Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(
              builder: (_) => SpecificAdsScreen(product: product),
            ),
          );
        }

        if (requireAuthOnTap) {
          AuthGate.check(context, navigate);
        } else {
          navigate();
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(22.r),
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
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(22.r),
                  ),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(22.r),
                      ),
                      child: product.imageUrl.startsWith('http')
                          ? CachedNetworkImage(
                              imageUrl: product.imageUrl,
                              fit: BoxFit.cover,
                              placeholder: (context, url) =>
                                  Container(color: AppColors.bgColor),
                              errorWidget: (context, url, error) => Image.asset(
                                AppImages.notfound,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Image.asset(product.imageUrl, fit: BoxFit.cover),
                    ),
                    if (product.videoUrl != null &&
                        product.videoUrl!.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(22.r),
                        ),
                        child: AutoPlayVideoPreview(
                          videoUrl: product.videoUrl!,
                          visibilityKey: '$visibilityKeyPrefix${product.id}',
                        ),
                      ),
                    Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: EdgeInsets.all(10.w),
                        child: BlocBuilder<FavoriteBloc, FavoriteState>(
                          builder: (context, favState) {
                            final isFav = favState.isFavorite(product.id);
                            return GestureDetector(
                              onTap: () => AuthGate.check(context, () {
                                context.read<FavoriteBloc>().add(
                                  ToggleFavorite(
                                    product.id,
                                    optimisticItem: product,
                                  ),
                                );
                              }),
                              child: Container(
                                width: 36.w,
                                height: 36.w,
                                decoration: const BoxDecoration(
                                  color: AppColors.whiteColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isFav
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 17.sp,
                                  color: AppColors.stepperTextColor,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    Positioned(
                      left: 10.w,
                      bottom: 10.h,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.stepperTextColor,
                          borderRadius: BorderRadius.circular(999.r),
                        ),
                        child: Text(
                          product.tag.toUpperCase() == 'NEW'
                              ? AppLocalizations.of(context)!.conditionNew
                              : (product.tag.toUpperCase() == 'USED'
                                    ? AppLocalizations.of(
                                        context,
                                      )!.conditionUsed
                                    : product.tag.toUpperCase()),
                          style: AppTextStyles.title1.copyWith(
                            fontSize: 8.sp,
                            color: AppColors.whiteColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.price,
                    style: AppTextStyles.title2.copyWith(
                      color: AppColors.blackTextColor,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(product.title, style: AppTextStyles.descriptions2),
                  SizedBox(height: 2.h),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 13.sp,
                        color: const Color(0xFFA1A8B7),
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: Text(
                          product.displayLocation,
                          style: AppTextStyles.bodyMedium20.copyWith(
                            fontSize: 11.sp,
                            color: AppColors.cardLightTextColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    product.timeAgo.isNotEmpty
                        ? product.timeAgo
                        : AppLocalizations.of(context)!.justNow,
                    style: AppTextStyles.bodyMedium20.copyWith(
                      fontSize: 11.sp,
                      color: AppColors.cardLightTextColor,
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
}
