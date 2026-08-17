import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/core/widgets/universal_product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/styles/app_layout.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/features/ad_details/presentation/pages/ad_details_screen.dart';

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
    return GridView.builder(
      itemCount: products.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
        mainAxisSpacing: 12.h,
        crossAxisSpacing: 12.w,
        childAspectRatio: AppLayout.adGridAspectRatio,
      ),
      itemBuilder: (context, index) {
        final product = products[index];
        return UniversalProductCard(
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
        );
      },
    );
  }
}
