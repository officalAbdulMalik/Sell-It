import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdPhotosSection extends StatelessWidget {
  const AdPhotosSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Main large image
        ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: Image.asset(
            AppImages.banner,
            width: double.infinity,
            height: 200.h,
            fit: BoxFit.cover,
          ),
        ),
        SizedBox(height: 12.h),
        // Grid of smaller images
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12.h,
            crossAxisSpacing: 12.w,
            childAspectRatio: 1.2,
          ),
          itemCount: 4,
          itemBuilder: (context, index) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: Image.asset(AppImages.banner, fit: BoxFit.cover),
            );
          },
        ),
      ],
    );
  }
}
