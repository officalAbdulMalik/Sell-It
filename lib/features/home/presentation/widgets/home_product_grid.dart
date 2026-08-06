import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/features/home/presentation/widgets/home_product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
        childAspectRatio: 0.76,
      ),
      itemBuilder: (context, index) => HomeProductCard(
        product: products[index],
        visibilityKeyPrefix: '$visibilityKeyPrefix$index-',
        requireAuthOnTap: requireAuthOnTap,
      ),
    );
  }
}
