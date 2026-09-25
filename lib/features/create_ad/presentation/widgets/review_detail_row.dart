import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';

/// Row widget displaying a field label, value, and edit/delete actions.
class ReviewDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  const ReviewDetailRow({
    super.key,
    required this.label,
    required this.value,
    this.onDelete,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 16.sp),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.description1.copyWith(
                    color: AppColors.titleTextColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.sp,
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: onEdit,
                  child: Text(
                    value,
                    textAlign: TextAlign.right,
                    style: AppTextStyles.description1.copyWith(
                      color: AppColors.stepperTextColor,
                      fontWeight: FontWeight.w500,
                      fontSize: 13.sp,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8.sp),
              if (onDelete != null)
                GestureDetector(
                  onTap: onDelete,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: 8.sp,
                      top: 4.sp,
                      bottom: 4.sp,
                    ),
                    child: Image.asset(
                      AppImages.deleteIcon,
                      width: 15.sp,
                      height: 15.sp,
                    ),
                  ),
                ),
              if (onEdit != null && onDelete == null)
                GestureDetector(
                  onTap: onEdit,
                  child: Icon(
                    Icons.edit,
                    size: 16.sp,
                    color: AppColors.stepperTextColor,
                  ),
                ),
            ],
          ),
        ),
        Divider(
          color: Colors.grey.withValues(alpha: 0.2),
          height: 1,
          thickness: 1,
        ),
      ],
    );
  }
}
