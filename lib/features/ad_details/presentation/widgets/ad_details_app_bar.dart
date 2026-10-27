import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/share_helper.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_event.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_state.dart';
import 'package:cell_it/core/services/marketplace_analytics_service.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class AdDetailsAppBar extends StatelessWidget implements PreferredSizeWidget {
  final HomeProductData product;

  const AdDetailsAppBar({super.key, required this.product});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return AppBar(
      backgroundColor: AppColors.whiteColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        icon: Image.asset(
          AppImages.arrowleft,
          matchTextDirection: true,
          height: isLandscape ? 24 : 24.sp,
          width: isLandscape ? 24 : 24.sp,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        GestureDetector(
          onTap: () {
            ShareHelper.shareAd(
              context: context,
              imageUrl: product.imageUrl,
              text: context.l10n.shareProductText(
                '${product.title}',
                '${product.price}',
                'https://cell-it-7ba63.web.app/ad/${product.id}',
              ),
            );
          },
          child: Container(
            width: isLandscape ? 36 : 36.sp,
            height: isLandscape ? 36 : 36.sp,
            decoration: const BoxDecoration(
              color: AppColors.containerColor, // Dark circle
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Image.asset(
              AppImages.share,
              height: isLandscape ? 13 : 13.sp,
              width: isLandscape ? 13 : 13.sp,
            ),
          ),
        ),
        SizedBox(width: 8.sp),
        BlocBuilder<FavoriteBloc, FavoriteState>(
          builder: (context, favState) {
            final isFav = favState.isFavorite(product.id);
            return GestureDetector(
              onTap: () {
                AuthGate.check(context, () {
                  context.read<FavoriteBloc>().add(
                    ToggleFavorite(product.id, optimisticItem: product),
                  );
                  if (!isFav) {
                    MarketplaceAnalyticsService().trackInteraction(
                      product.id,
                      'save',
                    );
                  }
                });
              },
              child: Container(
                width: isLandscape ? 36 : 36.sp,
                height: isLandscape ? 36 : 36.sp,
                decoration: const BoxDecoration(
                  color: Color(0xFFE0E7FF), // Light indigo circle
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: const Color(0xFF6366F1),
                  size: isLandscape ? 18 : 18.sp,
                ), // Indigo heart
              ),
            );
          },
        ),
        SizedBox(width: 16.sp),
      ],
    );
  }
}
