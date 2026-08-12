import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';

import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/features/create_ad/presentation/pages/analyzing_video_screen.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_step_app_bar.dart';
import 'dart:io';
import 'package:dotted_border/dotted_border.dart'; // We'll need this for the dashed box!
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

  /// Extra images picked by the user from the gallery.
  final List<String> _selectedImagePaths = [];

  /// Navigate to AnalyzingVideoScreen to perform the analysis.
  void _startAnalysis(String videoPath) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AnalyzingVideoScreen(
          videoPath: videoPath,
          imagePaths: List.unmodifiable(_selectedImagePaths),
        ),
      ),
    );
  }

  /// Record a new video with the camera.
  Future<void> _recordVideo() async {
    try {
      final XFile? video = await _picker.pickVideo(source: ImageSource.camera);
      if (video != null) {
        _startAnalysis(video.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Camera permissions denied. Please enable them in settings.',
            ),
          ),
        );
      }
    }
  }

  /// Pick an existing video from the gallery.
  Future<void> _pickFromLibrary() async {
    try {
      final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
      if (video != null) {
        _startAnalysis(video.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Gallery permissions denied. Please enable them in settings.',
            ),
          ),
        );
      }
    }
  }

  /// Pick additional product images from the gallery.
  Future<void> _pickImages() async {
    try {
      final List<XFile> picked = await _picker.pickMultiImage(imageQuality: 85);
      if (picked.isEmpty) return;
      setState(() {
        for (final img in picked) {
          if (!_selectedImagePaths.contains(img.path)) {
            _selectedImagePaths.add(img.path);
          }
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Gallery permissions denied. Please enable them in settings.',
            ),
          ),
        );
      }
    }
  }

  /// Remove a picked image from the list.
  void _removeImage(int index) {
    setState(() => _selectedImagePaths.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    if (Responsive.isTablet(context)) {
      return Scaffold(
        backgroundColor: const Color(0xFF222222),
        body: _buildTabletLayout(),
      );
    }
    return _buildMobileLayout();
  }

  Widget _buildTabletLayout() {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1000),
        decoration: const BoxDecoration(color: AppColors.whiteColor),
        child: Column(
          children: [
            SafeArea(bottom: false, child: _buildTabletHeader()),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 100.w,
                    vertical: 80.h,
                  ),
                  child: Column(
                    children: [
                      // Upload Box
                      DottedBorder(
                        color: const Color(0xFF8F9BFF),
                        strokeWidth: 1,
                        dashPattern: const [6, 4],
                        borderType: BorderType.RRect,
                        radius: Radius.circular(16.r),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F9FE),
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 60.h),
                          child: Column(
                            children: [
                              Container(
                                width: 56.w,
                                height: 56.w,
                                decoration: BoxDecoration(
                                  color: AppColors.stepperTextColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.upload_rounded,
                                  color: Colors.white,
                                  size: 28.sp,
                                ),
                              ),
                              SizedBox(height: 24.h),
                              Text(
                                'Drag & drop your video here',
                                style: TextStyle(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.color1E1E1E,
                                ),
                              ),
                              SizedBox(height: 12.h),
                              Text(
                                'Add one video up to 60 seconds and up to 10 photos—\nyou can select multiple files at once',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodyMedium20.copyWith(
                                  color: AppColors.subtitleTextColor,
                                ),
                              ),
                              SizedBox(height: 24.h),
                              ElevatedButton(
                                onPressed: _pickFromLibrary,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.stepperTextColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 32.w,
                                    vertical: 16.h,
                                  ),
                                ),
                                child: Text(
                                  'Browse files',
                                  style: AppTextStyles.buttonText4.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              Text(
                                'MP4 · MOV · MKV · WebM · AVI',
                                style: AppTextStyles.bodyMedium20.copyWith(
                                  color: AppColors.stepperTextColor,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 40.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            height: 1,
                            width: 100.w,
                            color: const Color(0xFFE2E8F0),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            child: Text(
                              'OR',
                              style: TextStyle(
                                color: AppColors.stepperTextColor,
                                fontSize: 14.sp,
                              ),
                            ),
                          ),
                          Container(
                            height: 1,
                            width: 100.w,
                            color: const Color(0xFFE2E8F0),
                          ),
                        ],
                      ),
                      SizedBox(height: 40.h),
                      OutlinedButton.icon(
                        onPressed: _recordVideo,
                        icon: const Icon(
                          Icons.videocam_outlined,
                          color: Colors.black,
                        ),
                        label: Text(
                          'Record with webcam',
                          style: AppTextStyles.buttonText4.copyWith(
                            color: Colors.black,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 32.w,
                            vertical: 16.h,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabletHeader() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: AppColors.color1E1E1E,
              size: 24.sp,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          Text(
            'Create Listing',
            style: AppTextStyles.appBarTitle.copyWith(fontSize: 20.sp),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: const Color(0xFFE0E7FF),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              '1 / 4',
              style: TextStyle(
                color: AppColors.stepperTextColor,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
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

            SizedBox(height: 16.h),

            // ── Selected images strip ──────────────────────────────────────
            if (_selectedImagePaths.isNotEmpty) ...[
              SizedBox(
                height: 72.h,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: _selectedImagePaths.length + 1,
                  itemBuilder: (context, index) {
                    // Last item: "+ Add more" tile
                    if (index == _selectedImagePaths.length) {
                      return GestureDetector(
                        onTap: _pickImages,
                        child: Container(
                          width: 64.w,
                          height: 64.h,
                          margin: EdgeInsets.only(right: 8.w),
                          decoration: BoxDecoration(
                            color: AppColors.ScrollColor,
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(
                              color: AppColors.stepperTextColor,
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            Icons.add_rounded,
                            color: AppColors.stepperTextColor,
                            size: 24.sp,
                          ),
                        ),
                      );
                    }
                    final imgPath = _selectedImagePaths[index];
                    return Stack(
                      children: [
                        Container(
                          width: 64.w,
                          height: 64.h,
                          margin: EdgeInsets.only(right: 8.w),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.r),
                            image: DecorationImage(
                              image: FileImage(File(imgPath)),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 2.h,
                          right: 10.w,
                          child: GestureDetector(
                            onTap: () => _removeImage(index),
                            child: Container(
                              width: 18.w,
                              height: 18.h,
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 12.sp,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              SizedBox(height: 8.h),
            ],

            // Record Button
            GestureDetector(
              onTap: _recordVideo,
              child: Center(
                child: Image.asset(
                  AppImages.capture,
                  fit: BoxFit.contain,
                  height: 84.h,
                ),
              ),
            ),

            // SizedBox(height: 14.h),

            // Choose from library
            TextButton.icon(
              onPressed: _pickFromLibrary,
              icon: Image.asset(AppImages.upload, height: 15.h, width: 14.w),
              label: Text(
                'Choose from library',
                style: AppTextStyles.buttonText5,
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
