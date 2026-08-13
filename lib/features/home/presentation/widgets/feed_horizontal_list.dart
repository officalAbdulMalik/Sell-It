import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_product_card.dart';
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
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(
            items.length,
            (i) => Padding(
              padding: EdgeInsets.only(right: i == items.length - 1 ? 0 : 12.w),
              child: FeedProductCard(
                item: items[i],
                onTap: onItemTap != null ? () => onItemTap!(items[i]) : null,
                visibilityKeyPrefix: 'feed-$listId-',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
