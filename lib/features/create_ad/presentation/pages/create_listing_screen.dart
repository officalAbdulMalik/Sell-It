import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';

import 'package:cell_it/features/create_ad/presentation/pages/analyzing_video_screen.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_step_app_bar.dart';
import 'dart:io';
import 'package:dotted_border/dotted_border.dart'; // We'll need this for the dashed box!
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_tablet_step_header.dart';
import 'package:cell_it/core/utils/responsive.dart';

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

  Future<void> _recordVideo() async {
    try {
      final XFile? video = await _picker.pickVideo(
        source: ImageSource.camera,
        maxDuration: const Duration(seconds: 60),
      );
      if (video != null) {
        _startAnalysis(video.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Camera unavailable or permission denied: ${e.toString()}',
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
      return _buildTabletLayout();
    }
    return _buildMobileLayout();
  }

  Widget _buildTabletLayout() {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      body: SafeArea(
        child: Column(
          children: [
            CustomTabletStepHeader(
              title: 'Create Listing',
              currentStep: widget.currentStep,
              totalSteps: widget.totalSteps,
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Center(
                        child: Container(
                          constraints: BoxConstraints(maxWidth: 680.sp),
                          padding: EdgeInsets.symmetric(
                            horizontal: 24.sp,
                            vertical: 32.sp,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Upload Box
                              DottedBorder(
                                color: AppColors.stepperTextColor.withValues(
                                  alpha: 0.35,
                                ),
                                strokeWidth: 1.5,
                                dashPattern: const [6, 4],
                                borderType: BorderType.RRect,
                                radius: Radius.circular(20.r),
                                child: Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF3F6FF),
                                    borderRadius: BorderRadius.circular(20.r),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    vertical: 44.sp,
                                    horizontal: 24.sp,
                                  ),
                                  child: Column(
                                    children: [
                                      Container(
                                        width: 60.sp,
                                        height: 60.sp,
                                        decoration: BoxDecoration(
                                          color: AppColors.stepperTextColor,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              offset: const Offset(0, 8),
                                              blurRadius: 20,
                                              color: const Color(
                                                0xFF4B5AF7,
                                              ).withValues(alpha: 0.30),
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          Icons.file_upload_outlined,
                                          color: Colors.white,
                                          size: 30.sp,
                                        ),
                                      ),
                                      SizedBox(height: 18.sp),
                                      Text(
                                        'Drag & drop your video here',
                                        style: AppTextStyles.title1.copyWith(
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.black17191F,
                                        ),
                                      ),
                                      SizedBox(height: 12.sp),
                                      Text(
                                        'Add one video up to 60 seconds and up to 10 photos—\nyou can select multiple files at once',
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles.bodyMedium17
                                            .copyWith(
                                              fontSize: 13.sp,
                                              height: 1.5,
                                              color: AppColors.textColor7D828F,
                                            ),
                                      ),
                                      SizedBox(height: 20.sp),
                                      ElevatedButton(
                                        onPressed: _pickFromLibrary,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              AppColors.stepperTextColor,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10.r,
                                            ),
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 32.sp,
                                            vertical: 14.sp,
                                          ),
                                          elevation: 0,
                                        ),
                                        child: Text(
                                          'Browse files',
                                          style: AppTextStyles.buttonText4
                                              .copyWith(
                                                color: Colors.white,
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                      SizedBox(height: 16.sp),
                                      Text(
                                        'MP4 · MOV · MKV · WebM · AVI',
                                        style: AppTextStyles.bodyMedium15
                                            .copyWith(
                                              color: AppColors.textColorA6ABB8,
                                              fontSize: 12.sp,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 24.sp),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    height: 1,
                                    width: 160.sp,
                                    color: const Color(0xFFCBD5E1),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.sp,
                                    ),
                                    child: Text(
                                      'OR',
                                      style: AppTextStyles.bodyMedium18
                                          .copyWith(
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textColorA6ABB8,
                                          ),
                                    ),
                                  ),
                                  Container(
                                    height: 1,
                                    width: 160.sp,
                                    color: const Color(0xFFCBD5E1),
                                  ),
                                ],
                              ),
                              SizedBox(height: 24.sp),
                              OutlinedButton.icon(
                                onPressed: _recordVideo,
                                icon: Icon(
                                  Icons.videocam_outlined,
                                  color: AppColors.black17191F,
                                  size: 20.sp,
                                ),
                                label: Text(
                                  'Record with webcam',
                                  style: AppTextStyles.buttonText4.copyWith(
                                    color: AppColors.black17191F,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                    color: Color(0xFFE2E8F0),
                                  ),
                                  backgroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 24.sp,
                                    vertical: 14.sp,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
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
            SizedBox(height: 16.sp),

            // Camera Viewfinder area (static preview / placeholder)
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.sp),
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

            SizedBox(height: 16.sp),

            // ── Selected images strip ──────────────────────────────────────
            if (_selectedImagePaths.isNotEmpty) ...[
              SizedBox(
                height: 72.sp,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 16.sp),
                  itemCount: _selectedImagePaths.length + 1,
                  itemBuilder: (context, index) {
                    // Last item: "+ Add more" tile
                    if (index == _selectedImagePaths.length) {
                      return GestureDetector(
                        onTap: _pickImages,
                        child: Container(
                          width: 64.sp,
                          height: 64.sp,
                          margin: EdgeInsets.only(right: 8.sp),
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
                          width: 64.sp,
                          height: 64.sp,
                          margin: EdgeInsets.only(right: 8.sp),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.r),
                            image: DecorationImage(
                              image: FileImage(File(imgPath)),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 2.sp,
                          right: 10.sp,
                          child: GestureDetector(
                            onTap: () => _removeImage(index),
                            child: Container(
                              width: 18.sp,
                              height: 18.sp,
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
              SizedBox(height: 8.sp),
            ],

            // Record Button
            GestureDetector(
              onTap: _recordVideo,
              child: Center(
                child: Image.asset(
                  AppImages.capture,
                  fit: BoxFit.contain,
                  height: 84.sp,
                ),
              ),
            ),

            // SizedBox(height: 14.sp),

            // Choose from library
            TextButton.icon(
              onPressed: _pickFromLibrary,
              icon: Image.asset(AppImages.upload, height: 15.sp, width: 14.sp),
              label: Text(
                'Choose from library',
                style: AppTextStyles.buttonText5,
              ),
            ),
            SizedBox(height: 30.sp),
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
    final double size = 30.sp;
    final double thickness = 2.sp;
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
