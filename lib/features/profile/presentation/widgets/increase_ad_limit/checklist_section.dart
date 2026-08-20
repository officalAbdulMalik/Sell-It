import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/l10n/app_localizations.dart';

class ChecklistSection extends StatelessWidget {
  const ChecklistSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderOutlineColor),
      ),
      child: Column(
        children: [
          _buildListItem(AppImages.securePayment, l10n.securePayment),
          Divider(color: AppColors.borderOutlineColor, height: 24.sp),
          _buildListItem(AppImages.instantActivation, l10n.instantActivationCheck),
          Divider(color: AppColors.borderOutlineColor, height: 24.sp),
          _buildListItem(AppImages.hidden, l10n.noHiddenCharges),
          Divider(color: AppColors.borderOutlineColor, height: 24.sp),
          _buildListItem(AppImages.verified, l10n.verifiedMarketplace),
        ],
      ),
    );
  }

  Widget _buildListItem(String imagePath, String title) {
    return Row(
      children: [
        Image.asset(imagePath, height: 18.sp, width: 16.sp),
        SizedBox(width: 12.sp),
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.profileTitle.copyWith(
              fontSize: 13.sp,
              color: AppColors.limitColor,
            ),
          ),
        ),
        Icon(Icons.check, color: AppColors.stepperTextColor, size: 19.sp),
      ],
    );
  }
}
