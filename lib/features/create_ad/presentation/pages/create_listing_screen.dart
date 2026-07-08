import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/analyze_video_bloc.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/analyze_video_event.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/analyze_video_state.dart';
import 'package:cell_it/features/create_ad/presentation/pages/analyzing_video_screen.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_step_app_bar.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

class CreateListingScreen extends StatefulWidget {
  const CreateListingScreen({super.key});

  @override
  State<CreateListingScreen> createState() => _CreateListingScreenState();
}

class _CreateListingScreenState extends State<CreateListingScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  /// Navigate to AnalyzingVideoScreen to perform the analysis.
  void _startAnalysis(String videoPath) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AnalyzingVideoScreen(videoPath: videoPath),
      ),
    );
  }

  /// Record a new video with the camera.
  Future<void> _recordVideo() async {
    setState(() => _isLoading = true);
    try {
      final XFile? video = await _picker.pickVideo(source: ImageSource.camera);
      if (video != null) {
        if (!await _validateVideoSize(video.path)) return;
        _startAnalysis(video.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera permissions denied. Please enable them in settings.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Pick an existing video from the gallery.
  Future<void> _pickFromLibrary() async {
    setState(() => _isLoading = true);
    try {
      final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
      if (video != null) {
        if (!await _validateVideoSize(video.path)) return;
        _startAnalysis(video.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gallery permissions denied. Please enable them in settings.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<bool> _validateVideoSize(String path) async {
    final file = File(path);
    final sizeInBytes = await file.length();
    if (sizeInBytes > 50 * 1024 * 1024) { // 50MB limit
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Video is too large. Must be under 50MB.')),
        );
        setState(() => _isLoading = false);
      }
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: const CustomStepAppBar(
        title: 'Create Listing',
        currentStep: 1,
        totalSteps: 4,
      ),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 16.h),

            // Camera Viewfinder area (static preview / placeholder)
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppColors.ScrollColor,
                    image: DecorationImage(
                      image: AssetImage(AppImages.gradientCar),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Stack(
                    children: [
                      const Positioned(
                        top: 16,
                        left: 16,
                        child: _Corner(isTopLeft: true),
                      ),
                      const Positioned(
                        top: 16,
                        right: 16,
                        child: _Corner(isTopRight: true),
                      ),
                      const Positioned(
                        bottom: 16,
                        left: 16,
                        child: _Corner(isBottomLeft: true),
                      ),
                      const Positioned(
                        bottom: 16,
                        right: 16,
                        child: _Corner(isBottomRight: true),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SizedBox(height: 40.h),

            // Record Button or Loading Indicator
            _isLoading
                ? SizedBox(
                    height: 70.h,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.stepperTextColor,
                      ),
                    ),
                  )
                : GestureDetector(
                    onTap: _recordVideo,
                    child: Center(
                      child: Image.asset(
                        AppImages.capture,
                        fit: BoxFit.contain,
                        height: 70.h,
                      ),
                    ),
                  ),

            SizedBox(height: 30.h),

            // Choose from library
            Opacity(
              opacity: _isLoading ? 0.5 : 1.0,
              child: TextButton.icon(
                onPressed: _isLoading ? null : _pickFromLibrary,
                icon: Image.asset(AppImages.upload, height: 15.h, width: 14.w),
                label: Text(
                  'Choose from library',
                  style: AppTextStyles.buttonText5,
                ),
              ),
            ),

            SizedBox(height: 30.h),
          ],
        ),
      ),
    );
  }
}

// ─── Private corner widget ────────────────────────────────────────────────────

class _Corner extends StatelessWidget {
  final bool isTopLeft;
  final bool isTopRight;
  final bool isBottomLeft;
  final bool isBottomRight;

  const _Corner({
    this.isTopLeft = false,
    this.isTopRight = false,
    this.isBottomLeft = false,
    this.isBottomRight = false,
  });

  @override
  Widget build(BuildContext context) {
    final double size = 30.w;
    final double thickness = 2.w;
    final Color color = AppColors.stepperTextColor;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          if (isTopLeft || isTopRight)
            Positioned(
              top: 0,
              left: isTopLeft ? 0 : null,
              right: isTopRight ? 0 : null,
              child: Container(width: size, height: thickness, color: color),
            ),
          if (isBottomLeft || isBottomRight)
            Positioned(
              bottom: 0,
              left: isBottomLeft ? 0 : null,
              right: isBottomRight ? 0 : null,
              child: Container(width: size, height: thickness, color: color),
            ),
          if (isTopLeft || isBottomLeft)
            Positioned(
              left: 0,
              top: isTopLeft ? 0 : null,
              bottom: isBottomLeft ? 0 : null,
              child: Container(width: thickness, height: size, color: color),
            ),
          if (isTopRight || isBottomRight)
            Positioned(
              right: 0,
              top: isTopRight ? 0 : null,
              bottom: isBottomRight ? 0 : null,
              child: Container(width: thickness, height: size, color: color),
            ),
        ],
      ),
    );
  }
}
