import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:video_player/video_player.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_recommended_section.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/stat_data.dart';

class BottomSheetOption extends StatelessWidget {
  final String imagePath;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  const BottomSheetOption({
    super.key,
    required this.imagePath,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: isLandscape ? 12 : 16.sp),
        child: Row(
          children: [
            Image.asset(
              imagePath,
              width: isLandscape ? 17 : 17.sp,
              height: isLandscape ? 17 : 17.sp,
            ),
            SizedBox(width: 16.sp),
            Text(
              label,
              style: AppTextStyles.bodyMedium19.copyWith(
                fontSize: isLandscape ? 12.sp : null,
                color: isDestructive
                    ? AppColors.redColor1
                    : AppColors.blackTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
