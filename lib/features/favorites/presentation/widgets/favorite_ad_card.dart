import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_event.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/home/presentation/pages/feed_ad_detail_screen.dart';

class FavoriteAdCard extends StatelessWidget {
  final FeedItemModel item;

  const FavoriteAdCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute(
            builder: (_) => FeedAdDetailScreen(id: item.id, previewItem: item),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: item.firstImage.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: item.firstImage,
                      width: 100.w,
                      height: 100.h,
                      fit: BoxFit.cover,
                      fadeInDuration: Duration.zero,
                      fadeOutDuration: Duration.zero,
                      placeholderFadeInDuration: Duration.zero,
                      errorWidget: (context, url, error) {
                        return Container(
                          width: 100.w,
                          height: 100.h,
                          color: AppColors.ScrollColor,
                          child: Icon(
                            Icons.image,
                            color: AppColors.secondaryColor,
                          ),
                        );
                      },
                    )
                  : Container(
                      width: 100.w,
                      height: 100.h,
                      color: AppColors.ScrollColor,
                      child: Icon(Icons.image, color: AppColors.secondaryColor),
                    ),
            ),
            SizedBox(width: 16.w),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.displayPrice,
                              style: AppTextStyles.title2.copyWith(
                                color: AppColors.blackTextColor,
                              ),
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              item.displayTitle,
                              style: AppTextStyles.title2.copyWith(
                                color: AppColors.blackColor,
                                fontSize: 14.sp,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          context.read<FavoriteBloc>().add(
                            ToggleFavorite(item.id),
                          );
                        },
                        child: Icon(
                          Icons.favorite,
                          color: AppColors.stepperTextColor,
                          size: 20.sp,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  Row(
                    children: [
                      Image.asset(
                        AppImages.locationIcon,
                        color: AppColors.cardLightTextColor,
                        width: 12.w,
                        height: 12.h,
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: Text(
                          item.location,
                          style: AppTextStyles.bodyMedium20.copyWith(
                            fontSize: 11.6.sp,
                            color: AppColors.cardLightTextColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  Row(
                    children: [
                      Image.asset(
                        AppImages.categoryIcon,
                        color: AppColors.cardLightTextColor,
                        width: 12.w,
                        height: 12.h,
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Text(
                          item.category.isNotEmpty ? item.category : 'General',
                          style: AppTextStyles.bodyMedium20.copyWith(
                            fontSize: 11.6.sp,
                            color: AppColors.cardLightTextColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
}
