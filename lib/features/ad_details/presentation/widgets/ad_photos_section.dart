import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/ad_details/data/models/ad_details_model.dart';
import 'package:cell_it/features/ad_details/presentation/screens/image_gallery_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';

class AdPhotosSection extends StatelessWidget {
  final AdDetailsModel? data;
  final VoidCallback? onChatTapped;
  final VoidCallback? onCallTapped;
  const AdPhotosSection({
    super.key,
    this.data,
    this.onChatTapped,
    this.onCallTapped,
  });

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
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ImageGalleryScreen(
                  images: images,
                  initialIndex: 0,
                  onChatTapped: onChatTapped,
                  onCallTapped: onCallTapped,
                ),
              ),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: CachedNetworkImage(
              imageUrl: images[0],
              width: double.infinity,
              height: 200.sp,
              fit: BoxFit.cover,
              fadeInDuration: Duration.zero,
              fadeOutDuration: Duration.zero,
              placeholderFadeInDuration: Duration.zero,
            ),
          ),
        ),
        SizedBox(height: 12.sp),
        // Grid of smaller images
        if (images.length > 1)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12.sp,
              crossAxisSpacing: 12.sp,
              childAspectRatio: 1.2,
            ),
            itemCount: images.length - 1,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ImageGalleryScreen(
                        images: images,
                        initialIndex: index + 1,
                        onChatTapped: onChatTapped,
                        onCallTapped: onCallTapped,
                      ),
                    ),
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16.r),
                  child: CachedNetworkImage(
                    imageUrl: images[index + 1], 
                    fit: BoxFit.cover,
                    fadeInDuration: Duration.zero,
                    fadeOutDuration: Duration.zero,
                    placeholderFadeInDuration: Duration.zero,
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
