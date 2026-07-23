import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/home/presentation/widgets/feed_product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Horizontally scrollable list of [FeedProductCard] widgets.
class FeedHorizontalList extends StatelessWidget {
  final List<FeedItemModel> items;
  final void Function(FeedItemModel item)? onItemTap;

  const FeedHorizontalList({super.key, required this.items, this.onItemTap});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 215,
      child: ListView.separated(
        clipBehavior: Clip.none,
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.only(left: 2.w, right: 2.w, bottom: 15),
        physics: const BouncingScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, __) => SizedBox(width: 12.w),
        itemBuilder: (_, i) => FeedProductCard(
          item: items[i],
          onTap: onItemTap != null ? () => onItemTap!(items[i]) : null,
        ),
      ),
    );
  }
}
