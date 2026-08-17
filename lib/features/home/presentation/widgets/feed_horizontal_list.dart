import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/core/widgets/universal_product_card.dart';
import 'package:cell_it/features/home/presentation/pages/feed_ad_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Horizontally scrollable list of [FeedProductCard] widgets.
class FeedHorizontalList extends StatelessWidget {
  final List<FeedItemModel> items;
  final void Function(FeedItemModel item)? onItemTap;

  final String listId;

  const FeedHorizontalList({
    super.key,
    required this.items,
    this.onItemTap,
    required this.listId,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      clipBehavior: Clip.none,
      padding: EdgeInsets.only(bottom: 15.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(
          items.length,
          (i) {
            final item = items[i];
            return Padding(
              padding: EdgeInsets.only(right: i == items.length - 1 ? 0 : 12.w),
              child: UniversalProductCard(
                id: item.id,
                title: item.displayTitle,
                price: item.displayPrice,
                location: item.location,
                timeAgo: item.timeAgo,
                tag: item.aiAnalysis.detectedCondition,
                imageUrl: item.firstImage,
                videoUrl: item.videoUrl,
                rawItem: item,
                useAspectRatioConstraint: true, // Needs aspect ratio constraint in horizontal list
                onTap: () {
                  if (onItemTap != null) {
                    onItemTap!(item);
                  } else {
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute(
                        builder: (_) => FeedAdDetailScreen(id: item.id, previewItem: item),
                      ),
                    );
                  }
                },
                visibilityKeyPrefix: 'feed-$listId-',
              ),
            );
          },
        ),
      ),
    );
  }
}
