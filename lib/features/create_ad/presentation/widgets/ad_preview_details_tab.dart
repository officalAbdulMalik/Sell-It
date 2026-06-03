import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdPreviewDetailsTab extends StatelessWidget {
  const AdPreviewDetailsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DetailRow(label: 'Brand', value: 'Apple'),
          const Divider(color: AppColors.ScrollColor, height: 1),
          _DetailRow(label: 'Model', value: 'MacBook Pro 16"'),
          const Divider(color: AppColors.ScrollColor, height: 1),
          _DetailRow(label: 'Year', value: '2023'),
          const Divider(color: AppColors.ScrollColor, height: 1),
          _DetailRow(label: 'Processor', value: 'M3 Pro (12-core)'),
          const Divider(color: AppColors.ScrollColor, height: 1),
          _DetailRow(label: 'Memory', value: '18GB Unified'),
          const Divider(color: AppColors.ScrollColor, height: 1),
          _DetailRow(label: 'Storage', value: '512GB SSD'),
          const Divider(color: AppColors.ScrollColor, height: 1),
          _DetailRow(label: 'Retail Price', value: '\$3,499 new'),
          SizedBox(height: 12.h),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Show all 12 fields',
                  style: AppTextStyles.buttonText2.copyWith(
                    color: AppColors.stepperTextColor,
                    fontSize: 12.sp,
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.stepperTextColor,
                  size: 16.sp,
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.description1.copyWith(
              color: AppColors.titleTextColor,
              fontWeight: FontWeight.w600,
              fontSize: 12.sp,
            ),
          ),
          Text(
            value,
            style: AppTextStyles.description1.copyWith(
              color: AppColors.stepperTextColor,
              fontWeight: FontWeight.w500,
              fontSize: 12.sp,
            ),
          ),
        ],
      ),
    );
  }
}
