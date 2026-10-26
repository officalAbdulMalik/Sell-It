import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/core/utils/image_cache_key.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/video_player_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ImageHeader extends StatelessWidget {
  final String imageUrl;
  final String? videoUrl;
  final bool autoPlay;

  const ImageHeader({
    super.key,
    required this.imageUrl,
    this.videoUrl,
    this.autoPlay = true,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveVideo = videoUrl?.trim();
    if (effectiveVideo != null && effectiveVideo.isNotEmpty) {
      return VideoPlayerWidget(
        videoUrl: effectiveVideo,
        thumbnailUrl: imageUrl,
        autoPlay: autoPlay,
      );
    }

    final resolvedImageUrl = ApiUrl.resolveUrl(imageUrl);
    if (resolvedImageUrl.isEmpty) {
      return Container(
        color: const Color(0xFFF3F4F6),
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 48.sp,
          color: AppColors.cardLightTextColor,
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: resolvedImageUrl,
      cacheKey: imageCacheKey(resolvedImageUrl),
      fit: BoxFit.cover,
      placeholder: (_, __) => Container(
        color: const Color(0xFFF3F4F6),
        child: const Center(
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      errorWidget: (_, __, ___) => Container(
        color: const Color(0xFFF3F4F6),
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 48.sp,
          color: AppColors.cardLightTextColor,
        ),
      ),
    );
  }
}
