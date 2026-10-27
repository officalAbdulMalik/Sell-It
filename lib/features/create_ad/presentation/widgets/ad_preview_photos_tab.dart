import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';

import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class AdPreviewPhotosTab extends StatelessWidget {
  final BuybackAnalyzeResponseModel data;

  const AdPreviewPhotosTab({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final images = data.localImagePaths;

    if (images.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(32.sp),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          children: [
            Icon(
              Icons.image_outlined,
              color: AppColors.cardLightTextColor,
              size: 40.sp,
            ),
            SizedBox(height: 8.sp),
            Text(
              context.l10n.noPhotosAvailable,
              style: TextStyle(
                color: AppColors.cardLightTextColor,
                fontSize: 13.sp,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hero image — first extracted frame
        GestureDetector(
          onTap: () => _openViewer(context, images, 0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: _buildImage(images[0]),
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
              onTap: () => _openViewer(context, images, i + 1),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: _buildImage(images[i + 1]),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildImage(String path) {
    final isNetwork = path.startsWith('http');
    if (isNetwork) {
      return Image.network(
        path,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _brokenImage(),
      );
    }
    return Image.file(
      File(path),
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _brokenImage(),
    );
  }

  Widget _brokenImage() => Container(
    color: AppColors.borderOutlineColor,
    child: Icon(Icons.image_outlined, color: AppColors.cardLightTextColor),
  );

  void _openViewer(
    BuildContext context,
    List<String> images,
    int initialIndex,
  ) {
    // Simple full-screen viewer for local images
    Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder(
        opaque: false,
        pageBuilder: (context, _, __) =>
            _LocalFullScreenViewer(images: images, initialIndex: initialIndex),
      ),
    );
  }
}

/// A simple full-screen swipe-able image viewer for local file paths.
class _LocalFullScreenViewer extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const _LocalFullScreenViewer({
    required this.images,
    required this.initialIndex,
  });

  @override
  State<_LocalFullScreenViewer> createState() => _LocalFullScreenViewerState();
}

class _LocalFullScreenViewerState extends State<_LocalFullScreenViewer> {
  late PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.images.length,
        itemBuilder: (context, index) {
          final path = widget.images[index];
          final isNetwork = path.startsWith('http');
          return Center(
            child: isNetwork
                ? Image.network(path, fit: BoxFit.contain)
                : Image.file(File(path), fit: BoxFit.contain),
          );
        },
      ),
    );
  }
}
