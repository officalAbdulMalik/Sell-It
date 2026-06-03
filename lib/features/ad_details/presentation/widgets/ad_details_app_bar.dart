import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';

class AdDetailsAppBar extends StatelessWidget implements PreferredSizeWidget {
  final HomeProductData product;

  const AdDetailsAppBar({super.key, required this.product});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.whiteColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        icon: Image.asset(AppImages.arrowleft, height: 24.h, width: 24.w),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        GestureDetector(
          onTap: () {
            Share.share(
              'Check out this amazing product: ${product.title} for ${product.price} on Cell It!',
            );
          },
          child: Container(
            width: 36.w,
            height: 36.w,
            decoration: const BoxDecoration(
              color: AppColors.containerColor, // Dark circle
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Image.asset(AppImages.share, height: 13.h, width: 13.w),
          ),
        ),
        SizedBox(width: 8.w),
        Container(
          width: 36.w,
          height: 36.w,
          decoration: const BoxDecoration(
            color: Color(0xFFE0E7FF), // Light indigo circle
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.favorite_rounded,
            color: const Color(0xFF6366F1),
            size: 18.sp,
          ), // Indigo heart
        ),
        SizedBox(width: 16.w),
      ],
    );
  }
}
