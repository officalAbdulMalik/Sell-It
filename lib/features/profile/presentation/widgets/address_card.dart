import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AddressCard extends StatelessWidget {
  final String title;
  final String phone;
  final String address;
  final bool isDefault;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const AddressCard({
    super.key,
    required this.title,
    required this.phone,
    required this.address,
    this.isDefault = false,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.sp),
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.borderOutlineColor, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.title2.copyWith(
                        color: AppColors.titleTextColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (isDefault) ...[
                      SizedBox(width: 8.sp),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.sp,
                          vertical: 4.sp,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.containercolor,
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Text(
                          'Default',
                          style: AppTextStyles.cardText1.copyWith(
                            fontSize: 10.sp,
                            color: AppColors.stepperTextColor,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 4.sp),
                Text(
                  phone,
                  style: AppTextStyles.profileTitle.copyWith(
                    color: AppColors.subtitleTextColor,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(height: 2.sp),
                Text(
                  address,
                  style: AppTextStyles.profileTitle.copyWith(
                    color: AppColors.subtitleTextColor,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              GestureDetector(
                onTap: onEdit,
                child: CircleAvatar(
                  radius: 16.r,
                  backgroundColor: AppColors.containercolor,
                  child: Image.asset(
                    AppImages.resubmit,
                    height: 12.sp,
                    width: 12.sp,
                  ),
                ),
              ),
              SizedBox(width: 8.sp),
              GestureDetector(
                onTap: onDelete,
                child: CircleAvatar(
                  radius: 16.r,
                  backgroundColor: AppColors.bannerColor1,
                  child: Image.asset(
                    AppImages.deleteAd,
                    height: 12.sp,
                    width: 12.sp,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
