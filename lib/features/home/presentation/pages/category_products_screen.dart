import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/home/presentation/pages/feed_ad_detail_screen.dart';
import 'package:cell_it/core/widgets/universal_product_card.dart';
import 'package:flutter/material.dart';
import 'package:cell_it/configs/styles/app_layout.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/utils/category_l10n_helper.dart';
import 'package:cell_it/core/localization/app_locale.dart';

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
            padding: EdgeInsets.only(right: 12.sp),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 4.sp),
              decoration: BoxDecoration(
                color: AppColors.containercolor,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                context.l10n.itemsCount(items.length),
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
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 16.sp),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isTablet = Responsive.isTablet(context);
                  final crossAxisCount = isTablet ? 3 : 2;
                  final spacing = 12.sp;
                  final itemWidth =
                      ((constraints.maxWidth -
                              (spacing * (crossAxisCount - 1))) /
                          crossAxisCount) -
                      1.0;

                  return Wrap(
                    spacing: spacing,
                    runSpacing: 12.sp,
                    children: items.map((item) {
                      return SizedBox(
                        width: itemWidth,
                        child: UniversalProductCard(
                          id: item.id,
                          title: item.displayTitle,
                          price: item.displayPrice,
                          location: item.location,
                          timeAgo: item.timeAgo,
                          tag: item.aiAnalysis.detectedCondition.isNotEmpty
                              ? item.aiAnalysis.detectedCondition
                              : 'Used',
                          imageUrl: item.firstImage.isNotEmpty
                              ? ApiUrl.resolveUrl(item.firstImage)
                              : AppImages.notfound,
                          videoUrl: item.videoUrl,
                          rawItem: item,
                          onTap: () {
                            Navigator.of(context, rootNavigator: true).push(
                              MaterialPageRoute(
                                builder: (_) => FeedAdDetailScreen(
                                  id: item.id,
                                  previewItem: item,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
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
        padding: EdgeInsets.symmetric(horizontal: 32.sp),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.category_outlined,
              size: 64.sp,
              color: AppColors.borderDashedOutlineColor,
            ),
            SizedBox(height: 16.sp),
            Text(
              context.l10n.noItemsInCategory(
                CategoryL10nHelper.getLocalizedCategory(context, categoryName),
              ),
              textAlign: TextAlign.center,
              style: AppTextStyles.title2.copyWith(
                color: AppColors.cardLightTextColor,
              ),
            ),
            SizedBox(height: 8.sp),
            Text(
              context.l10n.checkBackLater,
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
