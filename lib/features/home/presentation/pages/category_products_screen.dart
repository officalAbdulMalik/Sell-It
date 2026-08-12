import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/home/presentation/pages/feed_ad_detail_screen.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CategoryProductsScreen extends StatelessWidget {
  final String categoryName;
  final List<FeedItemModel> items;

  const CategoryProductsScreen({
    super.key,
    required this.categoryName,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        backgroundColor: AppColors.whiteColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18.sp,
            color: AppColors.titleTextColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          categoryName,
          style: AppTextStyles.title2.copyWith(fontSize: 17.sp),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 12.w),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: AppColors.containercolor,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                '${items.length} items',
                style: AppTextStyles.cardText.copyWith(
                  color: AppColors.stepperTextColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 11.sp,
                ),
              ),
            ),
          ),
        ],
      ),
      body: items.isEmpty
          ? _EmptyState(categoryName: categoryName)
          : GridView.builder(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 100.h),
              itemCount: items.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14.h,
                crossAxisSpacing: 12.w,
                childAspectRatio: 0.72,
              ),
              itemBuilder: (_, i) => _GridFeedCard(item: items[i]),
            ),
    );
  }
}

// ── Full-size grid card ───────────────────────────────────────────────────────

class _GridFeedCard extends StatelessWidget {
  final FeedItemModel item;

  const _GridFeedCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
          builder: (_) => FeedAdDetailScreen(id: item.id, previewItem: item),
        ),
      ),
      child: Container(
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
            // Image
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(18.r)),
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
                            errorWidget: (context, url, error) => _placeholder(),
                          )
                        : _placeholder(),
                    // Heart icon
                    Positioned(
                      top: 8.h,
                      right: 8.w,
                      child: Container(
                        width: 32.w,
                        height: 32.w,
                        decoration: const BoxDecoration(
                          color: AppColors.whiteColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.favorite_border_rounded,
                          size: 15.sp,
                          color: AppColors.stepperTextColor,
                        ),
                      ),
                    ),
                    // Condition badge
                    if (item.aiAnalysis.detectedCondition.isNotEmpty)
                      Positioned(
                        left: 8.w,
                        bottom: 8.h,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.stepperTextColor,
                            borderRadius: BorderRadius.circular(99.r),
                          ),
                          child: Text(
                            item.aiAnalysis.detectedCondition
                                .split(' ')
                                .first
                                .toUpperCase(),
                            style: AppTextStyles.cardText1.copyWith(
                              fontSize: 8.sp,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Info
            Padding(
              padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 12.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.displayPrice,
                    style: AppTextStyles.title2.copyWith(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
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
                  SizedBox(height: 3.h),
                  Row(
                    children: [
                      Icon(
                        Icons.person_outline,
                        size: 10.sp,
                        color: AppColors.cardLightTextColor,
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: Text(
                          item.user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.cardText.copyWith(
                            fontSize: 10.sp,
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

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final String categoryName;

  const _EmptyState({required this.categoryName});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.category_outlined,
              size: 64.sp,
              color: AppColors.borderDashedOutlineColor,
            ),
            SizedBox(height: 16.h),
            Text(
              'No items in "$categoryName"',
              textAlign: TextAlign.center,
              style: AppTextStyles.title2.copyWith(
                color: AppColors.cardLightTextColor,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Check back later for new listings.',
              textAlign: TextAlign.center,
              style: AppTextStyles.descriptions.copyWith(
                color: AppColors.cardLightTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
