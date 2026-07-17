import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/video_player_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';

class ImageHeader extends StatelessWidget {
  final String imageUrl;
  final String? videoUrl;
  const ImageHeader({required this.imageUrl, this.videoUrl});

  @override
  Widget build(BuildContext context) {
    if (videoUrl != null && videoUrl!.isNotEmpty) {
      return VideoPlayerWidget(videoUrl: videoUrl!);
    }

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        color: const Color(0xFFF3F4F6),
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 48,
          color: AppColors.cardLightTextColor,
        ),
      ),
    );
  }
}
