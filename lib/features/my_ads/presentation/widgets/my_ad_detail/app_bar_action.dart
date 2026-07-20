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


class AppBarAction extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color? bg;
  final bool isBgSolid;
  final VoidCallback onTap;

  const AppBarAction({
    required this.icon,
    required this.color,
    required this.onTap,
    this.bg,
    this.isBgSolid = false,
  });

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: isLandscape ? 34 : 34.w,
        height: isLandscape ? 34 : 34.w,
        decoration: BoxDecoration(
          color: bg != null
              ? (isBgSolid ? bg! : bg!.withValues(alpha: 0.10))
              : AppColors.whiteColor,
          shape: BoxShape.circle,
          boxShadow: bg == null
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 6,
                  ),
                ]
              : null,
        ),
        child: Icon(icon, size: isLandscape ? 17 : 17.sp, color: color),
      ),
    );
  }
}