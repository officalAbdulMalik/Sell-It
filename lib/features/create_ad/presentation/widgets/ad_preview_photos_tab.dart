import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';

import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/full_screen_image_viewer.dart';

class AdPreviewPhotosTab extends StatelessWidget {
  final AnalyzeVideoResponseModel data;

  const AdPreviewPhotosTab({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (data.extractedImages.isNotEmpty)
          GestureDetector(
            onTap: () {
              Navigator.of(context, rootNavigator: true).push(
                PageRouteBuilder(
                  opaque: false,
                  pageBuilder: (context, _, __) => FullScreenImageViewer(
                    images: data.extractedImages,
                    initialIndex: 0,
                  ),
                ),
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: Image.network(
                  data.extractedImages[0],
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.borderOutlineColor,
                    child: Icon(
                      Icons.image_outlined,
                      color: AppColors.cardLightTextColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (data.extractedImages.length > 1) ...[
          SizedBox(height: 12.h),
          GridView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: data.extractedImages.length - 1,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              childAspectRatio: 4 / 3,
            ),
            itemBuilder: (_, i) => GestureDetector(
              onTap: () {
                Navigator.of(context, rootNavigator: true).push(
                  PageRouteBuilder(
                    opaque: false,
                    pageBuilder: (context, _, __) => FullScreenImageViewer(
                      images: data.extractedImages,
                      initialIndex: i + 1,
                    ),
                  ),
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: Image.network(
                  data.extractedImages[i + 1],
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.borderOutlineColor,
                    child: Icon(
                      Icons.image_outlined,
                      color: AppColors.cardLightTextColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
