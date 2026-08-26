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
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/full_screen_image_viewer.dart';

class PhotosTab extends StatelessWidget {
  final MyAdModel ad;
  final MyAdDetailResponseModel? detailResponse;
  const PhotosTab({super.key, required this.ad, this.detailResponse});

  // Extra sample images for the grid
  static const List<String> _sampleImages = [
    'https://images.unsplash.com/photo-1621007947382-bb3c3994e3fb?w=400&q=80',
    'https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=400&q=80',
    'https://images.unsplash.com/photo-1592750475338-74b7b21085ab?w=400&q=80',
    'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=400&q=80',
    'https://images.unsplash.com/photo-1606152421802-db97b9c7a11b?w=400&q=80',
    'https://images.unsplash.com/photo-1610945265064-0e34e5519bbf?w=400&q=80',
  ];

  @override
  Widget build(BuildContext context) {
    List<String> images = _sampleImages;
    String? videoUrl;
    if (detailResponse?.data != null) {
      if (detailResponse!.data!.extractedImages.isNotEmpty) {
        images = detailResponse!.data!.extractedImages;
      }
      videoUrl = detailResponse!.data!.videoUrl;
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(16.sp, 10.sp, 16.sp, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (images.isNotEmpty)
            GestureDetector(
              onTap: () {
                Navigator.of(context, rootNavigator: true).push(
                  PageRouteBuilder(
                    opaque: false,
                    pageBuilder: (context, _, __) =>
                        FullScreenImageViewer(images: images, initialIndex: 0),
                  ),
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: AspectRatio(
                  aspectRatio: 16 / 10,
                  child: Image.network(
                    images[0],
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
          if (images.length > 1) ...[
            SizedBox(height: 12.sp),
            GridView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: images.length - 1,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12.sp,
                mainAxisSpacing: 12.sp,
                childAspectRatio: 4 / 3,
              ),
              itemBuilder: (_, i) => GestureDetector(
                onTap: () {
                  Navigator.of(context, rootNavigator: true).push(
                    PageRouteBuilder(
                      opaque: false,
                      pageBuilder: (context, _, __) => FullScreenImageViewer(
                        images: images,
                        initialIndex: i + 1,
                      ),
                    ),
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: Image.network(
                    images[i + 1],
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
      ),
    );
  }
}
