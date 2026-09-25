import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/core/widgets/universal_product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/features/home/presentation/pages/feed_ad_detail_screen.dart';

import 'package:cell_it/core/utils/responsive.dart';

class HomeProductGrid extends StatelessWidget {
  final List<HomeProductData> products;
  final String visibilityKeyPrefix;
  final bool requireAuthOnTap;

  const HomeProductGrid({
    super.key,
    required this.products,
    this.visibilityKeyPrefix = 'product-card-',
    this.requireAuthOnTap = false,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = Responsive.isTablet(context);
        final crossAxisCount = isTablet ? 3 : 2;
        final spacing = 12.sp;
        final itemWidth = ((constraints.maxWidth - (spacing * (crossAxisCount - 1))) / crossAxisCount) - 1.0;

        return Wrap(
          spacing: spacing,
          runSpacing: 12.sp,
          children: products.map((product) {
            return SizedBox(
              width: itemWidth,
              child: UniversalProductCard(
                id: product.id,
                title: product.title,
                price: product.price,
                location: product.displayLocation,
                timeAgo: product.timeAgo,
                tag: product.tag,
                imageUrl: product.imageUrl,
                videoUrl: product.videoUrl,
                rawItem: product,
                requireAuthOnTap: requireAuthOnTap,
                onTap: () {
                  void navigate() {
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute(
                        builder: (_) => FeedAdDetailScreen(
                          id: product.id,
                          previewImageUrl: product.imageUrl,
                          previewVideoUrl: product.videoUrl,
                        ),
                      ),
                    );
                  }

                  if (requireAuthOnTap) {
                    AuthGate.check(context, navigate);
                  } else {
                    navigate();
                  }
                },
              ),
            );
          }).toList(),
        );
      }
    );
  }
}
