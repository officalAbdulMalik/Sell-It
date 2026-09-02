import 'dart:io';

import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_result.dart';
import 'package:cell_it/core/utils/media_format.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Grid of the screenshots taken from the video.
///
/// Tiles decode at a reduced width on purpose: eight full-size WebPs decoded
/// at once would cost far more memory than the grid can show. The full
/// resolution image is decoded only in the viewer.
class PipelineFramesGrid extends StatelessWidget {
  final List<ExtractedFrame> frames;
  final ValueChanged<int> onFrameTap;

  const PipelineFramesGrid({
    super.key,
    required this.frames,
    required this.onFrameTap,
  });

  @override
  Widget build(BuildContext context) {
    final columns = Responsive.isMobile(context) ? 3 : 4;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 8.sp,
        mainAxisSpacing: 8.sp,
        childAspectRatio: 0.86,
      ),
      itemCount: frames.length,
      itemBuilder: (context, index) {
        final frame = frames[index];
        final isSharpest = frame.sharpnessRank == 0;

        return GestureDetector(
          onTap: () => onFrameTap(index),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.file(
                  File(frame.path),
                  fit: BoxFit.cover,
                  cacheWidth: 400,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (context, error, stack) => Container(
                    color: AppColors.ScrollColor,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.broken_image_outlined,
                      size: 20.sp,
                      color: AppColors.textColorA6ABB8,
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 6.sp,
                      vertical: 4.sp,
                    ),
                    color: AppColors.blackColor.withValues(alpha: 0.55),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          MediaFormat.preciseDuration(frame.timestamp),
                          style: AppTextStyles.cardText1.copyWith(
                            fontSize: 9.sp,
                          ),
                        ),
                        Text(
                          MediaFormat.bytes(frame.sizeBytes),
                          style: AppTextStyles.cardText1.copyWith(
                            fontSize: 9.sp,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (isSharpest)
                  Positioned(
                    top: 6.sp,
                    left: 6.sp,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.sp,
                        vertical: 2.sp,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.stepperTextColor,
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        'sharpest',
                        style: AppTextStyles.cardText1.copyWith(fontSize: 8.sp),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
