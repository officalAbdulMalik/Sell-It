import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/widgets/bottom_sheets/map_action_bottom_sheet.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdInfoHeader extends StatelessWidget {
  final HomeProductData product;

  const AdInfoHeader({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  product.price,
                  style: AppTextStyles.title.copyWith(fontSize: 24.sp),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1), // Indigo blue
                  borderRadius: BorderRadius.circular(999.r),
                ),
                child: Text(
                  product.tag.toUpperCase(),
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 9.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.whiteColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            product.title,
            style: AppTextStyles.title2.copyWith(fontSize: 16.sp),
          ),
          SizedBox(height: 12.h),
          GestureDetector(
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const MapActionBottomSheet(),
              );
            },
            child: Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  color: const Color(0xFF6366F1),
                  size: 16.sp,
                ),
                SizedBox(width: 4.w),
                Text(
                  product.location,
                  style: AppTextStyles.description.copyWith(
                    fontSize: 12.sp,
                    color: const Color(0xFF64748B),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: const Color(0xFF6366F1),
                  size: 16.sp,
                ),
                const Spacer(),
                Text(
                  product.timeAgo,
                  style: AppTextStyles.description.copyWith(
                    fontSize: 12.sp,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
