import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/home/presentation/pages/feed_ad_detail_screen.dart';
import 'package:cell_it/core/widgets/universal_product_card.dart';
import 'package:flutter/material.dart';
import 'package:cell_it/configs/styles/app_layout.dart';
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
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 160.h),
              itemCount: items.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14.h,
                crossAxisSpacing: 12.w,
                childAspectRatio: AppLayout.adGridAspectRatio,
              ),
              itemBuilder: (_, i) {
                final item = items[i];
                return UniversalProductCard(
                  id: item.id,
                  title: item.displayTitle,
                  price: item.displayPrice,
                  location: item.location,
                  timeAgo: item.timeAgo,
                  tag: item.aiAnalysis.detectedCondition,
                  imageUrl: item.firstImage,
                  videoUrl: item.videoUrl,
                  rawItem: item,
                  onTap: () {
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute(
                        builder: (_) => FeedAdDetailScreen(id: item.id, previewItem: item),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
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
