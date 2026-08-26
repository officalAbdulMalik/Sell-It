import 'dart:io';

import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_result.dart';
import 'package:cell_it/core/utils/media_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Full resolution viewer for the extracted frames.
///
/// No `cacheWidth` here: the point of this screen is to judge real capture
/// quality, so the WebP is decoded at its native size and can be pinch-zoomed.
class PipelineFrameViewerScreen extends StatefulWidget {
  final List<ExtractedFrame> frames;
  final int initialIndex;

  const PipelineFrameViewerScreen({
    super.key,
    required this.frames,
    this.initialIndex = 0,
  });

  @override
  State<PipelineFrameViewerScreen> createState() =>
      _PipelineFrameViewerScreenState();
}

class _PipelineFrameViewerScreenState extends State<PipelineFrameViewerScreen> {
  late final PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final frame = widget.frames[_index];

    return Scaffold(
      backgroundColor: AppColors.blackColor,
      appBar: AppBar(
        backgroundColor: AppColors.blackColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.whiteColor),
        title: Text(
          'Frame ${_index + 1} of ${widget.frames.length}',
          style: AppTextStyles.title2.copyWith(
            color: AppColors.whiteColor,
            fontSize: 15.sp,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.frames.length,
              onPageChanged: (index) => setState(() => _index = index),
              itemBuilder: (context, index) {
                return InteractiveViewer(
                  minScale: 1,
                  maxScale: 5,
                  child: Center(
                    child: Image.file(
                      File(widget.frames[index].path),
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 16.sp),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'at ${MediaFormat.preciseDuration(frame.timestamp)}',
                  style: AppTextStyles.descriptions.copyWith(
                    color: AppColors.whiteColor,
                  ),
                ),
                Text(
                  '${frame.width}x${frame.height} · '
                  '${MediaFormat.bytes(frame.sizeBytes)}',
                  style: AppTextStyles.descriptions.copyWith(
                    color: AppColors.textColorA6ABB8,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
