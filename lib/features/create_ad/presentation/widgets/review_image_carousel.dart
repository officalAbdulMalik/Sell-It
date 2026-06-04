import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ReviewImageCarousel extends StatelessWidget {
  final List<String> images;
  final int itemCount;

  const ReviewImageCarousel({
    super.key,
    this.images = const [],
    this.itemCount = 3,
  });

  @override
  Widget build(BuildContext context) {
    final count = images.isNotEmpty ? images.length : itemCount;
    return SizedBox(
      height: 120.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: count,
        itemBuilder: (context, index) {
          return Container(
            width: 120.w,
            margin: EdgeInsets.only(right: 12.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              image: DecorationImage(
                image: images.isNotEmpty
                    ? NetworkImage(images[index]) as ImageProvider
                    : const AssetImage(AppImages.gradientCar),
                fit: BoxFit.cover,
              ),
            ),
          );
        },
      ),
    );
  }
}
