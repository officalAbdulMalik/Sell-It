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
import 'package:cell_it/features/create_ad/presentation/widgets/custom_tablet_step_header.dart';

class CreateListingScreen extends StatefulWidget {
  final int currentStep;
  final int totalSteps;

  const CreateListingScreen({
    super.key,
    this.currentStep = 1,
    this.totalSteps = 4,
  });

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
        backgroundColor: AppColors.bgColor,
        body: _buildTabletLayout(),
      );
    }
    return _buildMobileLayout();
  }

  Widget _buildTabletLayout() {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1000),
        decoration: const BoxDecoration(color: AppColors.bgColor),
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: CustomTabletStepHeader(
                title: 'Create Listing',
                currentStep: widget.currentStep,
                totalSteps: widget.totalSteps,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 58.w),
                  child: Column(
                    children: [
                      SizedBox(height: 160.h),
                      // Upload Box
                      DottedBorder(
                        color: AppColors.stepperTextColor.withValues(alpha: 55),
                        strokeWidth: 1,
                        dashPattern: const [6, 4],
                        borderType: BorderType.RRect,
                        radius: Radius.circular(22.r),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F4FE),
                            borderRadius: BorderRadius.circular(22.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 60.h),
                          child: Column(
                            children: [
                              Container(
                                width: 66.w,
                                height: 66.w,
                                decoration: BoxDecoration(
                                  color: AppColors.stepperTextColor,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      offset: Offset(0, 10),
                                      blurRadius: 24,
                                      spreadRadius: 0,
                                      color: Color(
                                        0xff4B5AF7,
                                      ).withValues(alpha: 0.30),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(18.0),
                                  child: Image.asset(
                                    // height: 26.h,
                                    // width: 26.w,
                                    //  fit: BoxFit.contain,
                                    AppImages.uploadprofile,
                                  ),
                                ),
                              ),
                              SizedBox(height: 15.h),
                              Text(
                                'Drag & drop your video here',
                                style: AppTextStyles.title1.copyWith(
                                  fontSize: 18.sp,
                                  color: AppColors.black17191F,
                                ),
                              ),
                              SizedBox(height: 15.h),
                              Text(
                                'Add one video up to 60 seconds and up to 10 photos—\nyou can select multiple files at once',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodyMedium17.copyWith(
                                  fontSize: 14.sp,
                                  color: AppColors.textColor7D828F,
                                ),
                              ),
                              SizedBox(height: 15.h),
                              ElevatedButton(
                                onPressed: _pickFromLibrary,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.stepperTextColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 27.w,
                                    vertical: 14.h,
                                  ),
                                ),
                                child: Text(
                                  'Browse files',
                                  style: AppTextStyles.buttonText4.copyWith(
                                    color: Colors.white,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ),
                              SizedBox(height: 15.h),
                              Text(
                                'MP4 · MOV · MKV · WebM · AVI',
                                style: AppTextStyles.bodyMedium15.copyWith(
                                  color: AppColors.textColorA6ABB8,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 15.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            height: 1.5,
                            width: 220.w,
                            color: AppColors.textColorA6ABB8,
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            child: Text(
                              'OR',
                              style: AppTextStyles.bodyMedium18.copyWith(
                                fontSize: 15.sp,
                                color: AppColors.textColorA6ABB8,
                              ),
                            ),
                          ),
                          Container(
                            height: 1.5,
                            width: 220.w,
                            color: AppColors.textColorA6ABB8,
                          ),
                        ],
                      ),
                      SizedBox(height: 15.h),
                      OutlinedButton.icon(
                        onPressed: _recordVideo,
                        icon: Container(
                          height: 18.h,
                          width: 18.w,
                          decoration: BoxDecoration(
                            // color: AppColors.black17191F,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child: Image.asset(
                            AppImages.videoIcon,
                            // color: AppColors.whiteColor,
                            height: 17.h,
                            width: 19.w,
                          ),
                        ),
                        label: Text(
                          'Record with webcam',
                          style: AppTextStyles.buttonText4.copyWith(
                            color: AppColors.black17191F,
                            fontSize: 14.sp,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 22.w,
                            vertical: 13.h,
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

  Widget _buildMobileLayout() {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: CustomStepAppBar(
        title: 'Create Listing',
        currentStep: widget.currentStep,
        totalSteps: widget.totalSteps,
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
            // TextButton.icon(
            //   onPressed: _pickFromLibrary,
            //   icon: Image.asset(AppImages.upload, height: 15.h, width: 14.w),
            //   label: Text(
            //     'Choose from library',
            //     style: AppTextStyles.buttonText5,
            //   ),
            // ),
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
