import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_card.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_section_label.dart';
import 'package:cell_it/core/localization/app_locale.dart';

/// Card for previewing, uploading, and editing the ad's thumbnail image.
class ReviewThumbnailCard extends StatelessWidget {
  final String? localThumbnailPath;
  final String? thumbnailKey;
  final bool isUploading;
  final bool isTablet;
  final VoidCallback onPickThumbnail;

  const ReviewThumbnailCard({
    super.key,
    required this.localThumbnailPath,
    required this.thumbnailKey,
    required this.isUploading,
    required this.onPickThumbnail,
    this.isTablet = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasThumbnail =
        localThumbnailPath != null && localThumbnailPath!.isNotEmpty;

    return ReviewCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReviewSectionLabel(context.l10n.thumbnailImageSection),
          SizedBox(height: 10.sp),
          if (hasThumbnail)
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: Image.file(
                    File(localThumbnailPath!),
                    width: double.infinity,
                    height: isTablet ? 300.sp : 200.sp,
                    fit: BoxFit.cover,
                  ),
                ),
                if (thumbnailKey == null)
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12.r),
                      child: Container(
                        color: Colors.black.withValues(alpha: 0.3),
                        alignment: Alignment.center,
                        child: isUploading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                  ),
                Positioned(
                  top: 10.sp,
                  right: 10.sp,
                  child: GestureDetector(
                    onTap: isUploading ? null : onPickThumbnail,
                    child: Container(
                      padding: EdgeInsets.all(isTablet ? 8.sp : 6.sp),
                      decoration: BoxDecoration(
                        color: AppColors.whiteColor.withValues(alpha: 0.90),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.edit_outlined,
                        color: AppColors.stepperTextColor,
                        size: isTablet ? 20.sp : 18.sp,
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            GestureDetector(
              onTap: isUploading ? null : onPickThumbnail,
              child: DottedBorder(
                color: const Color(0xFF8F9BFF),
                strokeWidth: 1.5,
                dashPattern: const [6, 4],
                borderType: BorderType.RRect,
                radius: Radius.circular(12.r),
                child: Container(
                  width: double.infinity,
                  height: isTablet ? 300.sp : 160.sp,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FE),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 48.sp,
                        height: 48.sp,
                        decoration: BoxDecoration(
                          color: AppColors.stepperTextColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 30.sp,
                        ),
                      ),
                      SizedBox(height: 10.sp),
                      Text(
                        context.l10n.addThumbnailImage,
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          color: AppColors.stepperTextColor,
                          fontWeight: FontWeight.w600,
                          fontSize: isTablet ? 14.sp : 13.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
