import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/ad_details/data/models/ad_details_model.dart';

class AdPhotosSection extends StatelessWidget {
  final AdDetailsModel? data;
  const AdPhotosSection({super.key, this.data});

  @override
  Widget build(BuildContext context) {
    final images = data?.extractedImages ?? [];
    if (images.isEmpty) {
      return const SizedBox();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Main large image
        ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: Image.network(
            images[0],
            width: double.infinity,
            height: 200.h,
            fit: BoxFit.cover,
          ),
        ),
        SizedBox(height: 12.h),
        // Grid of smaller images
        if (images.length > 1)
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
            itemCount: images.length - 1,
            itemBuilder: (context, index) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: Image.network(images[index + 1], fit: BoxFit.cover),
              );
            },
          ),
      ],
    );
  }
}
