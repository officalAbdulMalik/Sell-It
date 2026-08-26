import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';

import 'package:cell_it/core/utils/responsive.dart';

class AppBarAction extends StatelessWidget {
  final String imagePath;

  final Color? bg;
  final bool isBgSolid;
  final VoidCallback onTap;
  final Color? imageColor;

  const AppBarAction({
    required this.imagePath,

    required this.onTap,
    this.bg,
    this.isBgSolid = false,
    this.imageColor,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        width: isTablet
            ? 36.sp
            : (isLandscape ? 34 : 34.sp),
        height: isTablet
            ? 36.sp
            : (isLandscape ? 34 : 34.sp),
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          border: Border.all(
            width: 1,
            color: AppColors.whiteColor.withValues(alpha: 0.8),
          ),
        ),
        child: Image.asset(
          imagePath,
          height: isTablet
              ? 18.sp
              : (isLandscape ? 17 : 14.sp),
          width: isTablet
              ? 18.sp
              : (isLandscape ? 17 : 14.sp),
          color: imageColor,
        ),
      ),
    );
  }
}
