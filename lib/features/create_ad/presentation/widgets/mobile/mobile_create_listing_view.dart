import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/listing_upload/listing_upload_state.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/prepare_media/prepare_media_state.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/app_video_player.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/camera_viewfinder_placeholder.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/create_listing_continue_button.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_step_app_bar.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/media_processing_bar.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/selected_images_strip.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class MobileCreateListingView extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final String? videoPath;
  final List<String> selectedImagePaths;
  final PrepareMediaState prepareMediaState;
  final ListingUploadState uploadState;
  final VoidCallback onRecordVideo;
  final VoidCallback onPickImages;
  final ValueChanged<int> onRemoveImage;
  final VoidCallback onContinue;
  final VoidCallback onRetryUpload;

  const MobileCreateListingView({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.videoPath,
    required this.selectedImagePaths,
    required this.prepareMediaState,
    required this.uploadState,
    required this.onRecordVideo,
    required this.onPickImages,
    required this.onRemoveImage,
    required this.onContinue,
    required this.onRetryUpload,
  });

  @override
  Widget build(BuildContext context) {
    final isProcessing = prepareMediaState is PrepareMediaInProgress;

    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: CustomStepAppBar(
        title: context.l10n.createListing,
        currentStep: currentStep,
        totalSteps: totalSteps,
      ),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 16.sp),

            // Camera viewfinder placeholder or recorded video preview
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.sp),
                child: videoPath != null
                    ? AppVideoPlayer(
                        videoPath: videoPath,
                        height: double.infinity,
                      )
                    : const CameraViewfinderPlaceholder(),
              ),
            ),

            // Local processing indicator
            if (prepareMediaState is PrepareMediaInProgress)
              MediaProcessingBar(
                label: (prepareMediaState as PrepareMediaInProgress).label,
                percent: (prepareMediaState as PrepareMediaInProgress).percent,
              ),

            // Server upload processing indicator
            if (uploadState is ListingUploadSigning)
              MediaProcessingBar(
                label: context.l10n.preparingSecureUpload,
                percent: 10,
              ),
            if (uploadState is ListingUploadInProgress)
              MediaProcessingBar(
                label: (uploadState as ListingUploadInProgress).status,
                percent: (uploadState as ListingUploadInProgress).percent,
              ),

            SizedBox(height: 16.sp),

            // Selected images strip
            SelectedImagesStrip(
              imagePaths: selectedImagePaths,
              onAddMore: onPickImages,
              onRemoveImage: onRemoveImage,
            ),

            // Record Button
            GestureDetector(
              onTap: isProcessing ? null : onRecordVideo,
              child: Opacity(
                opacity: isProcessing ? 0.5 : 1,
                child: Center(
                  child: Image.asset(
                    AppImages.capture,
                    fit: BoxFit.contain,
                    height: 84.sp,
                  ),
                ),
              ),
            ),

            // Continue / Retry button
            if (uploadState is! ListingUploadInitial) ...[
              SizedBox(height: 12.sp),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.sp),
                child: CreateListingContinueButton(
                  isBusy:
                      uploadState is ListingUploadSigning ||
                      uploadState is ListingUploadInProgress,
                  isFailed: uploadState is ListingUploadFailure,
                  onContinue: onContinue,
                  onRetry: onRetryUpload,
                ),
              ),
            ],
            SizedBox(height: 30.sp),
          ],
        ),
      ),
    );
  }
}
