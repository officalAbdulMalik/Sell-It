import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';

class AdPreviewPhotosTab extends StatelessWidget {
  final AnalyzeVideoResponseModel data;

  const AdPreviewPhotosTab({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (data.extractedImages.isNotEmpty)
          Container(
            width: double.infinity,
            height: 200.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              image: DecorationImage(
                image: NetworkImage(data.extractedImages[0]),
                fit: BoxFit.cover,
              ),
            ),
          ),
        SizedBox(height: 12.h),
        if (data.extractedImages.length > 1)
          GridView.count(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12.w,
            mainAxisSpacing: 12.h,
            childAspectRatio: 1.2,
            children: List.generate(
              data.extractedImages.length - 1,
              (index) => Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  image: DecorationImage(
                    image: NetworkImage(data.extractedImages[index + 1]),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
