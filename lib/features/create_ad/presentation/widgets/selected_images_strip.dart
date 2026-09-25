import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';

/// Horizontal image preview strip with "+ Add more" tile and remove button.
class SelectedImagesStrip extends StatelessWidget {
  final List<String> imagePaths;
  final VoidCallback onAddMore;
  final ValueChanged<int> onRemoveImage;

  const SelectedImagesStrip({
    super.key,
    required this.imagePaths,
    required this.onAddMore,
    required this.onRemoveImage,
  });

  @override
  Widget build(BuildContext context) {
    if (imagePaths.isEmpty) return const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 72.sp,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16.sp),
            itemCount: imagePaths.length + 1,
            itemBuilder: (context, index) {
              // Last item: "+ Add more" tile
              if (index == imagePaths.length) {
                return GestureDetector(
                  onTap: onAddMore,
                  child: Container(
                    width: 64.sp,
                    height: 64.sp,
                    margin: EdgeInsets.only(right: 8.sp),
                    decoration: BoxDecoration(
                      color: AppColors.ScrollColor,
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(
                        color: AppColors.stepperTextColor,
                        width: 1.5,
                      ),
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      color: AppColors.stepperTextColor,
                      size: 24.sp,
                    ),
                  ),
                );
              }
              final imgPath = imagePaths[index];
              return Stack(
                children: [
                  Container(
                    width: 64.sp,
                    height: 64.sp,
                    margin: EdgeInsets.only(right: 8.sp),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.r),
                      image: DecorationImage(
                        image: FileImage(File(imgPath)),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 2.sp,
                    right: 10.sp,
                    child: GestureDetector(
                      onTap: () => onRemoveImage(index),
                      child: Container(
                        width: 18.sp,
                        height: 18.sp,
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 12.sp,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        SizedBox(height: 8.sp),
      ],
    );
  }
}
