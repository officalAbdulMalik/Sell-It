import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/listing_upload/listing_upload_state.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/prepare_media/prepare_media_state.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/app_video_player.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/create_listing_continue_button.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_tablet_step_header.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/media_processing_bar.dart';

class TabletCreateListingView extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final String? videoPath;
  final PrepareMediaState prepareMediaState;
  final ListingUploadState uploadState;
  final VoidCallback onPickFromLibrary;
  final VoidCallback onRecordVideo;
  final VoidCallback onContinue;
  final VoidCallback onRetryUpload;

  const TabletCreateListingView({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.videoPath,
    required this.prepareMediaState,
    required this.uploadState,
    required this.onPickFromLibrary,
    required this.onRecordVideo,
    required this.onContinue,
    required this.onRetryUpload,
  });

  @override
  Widget build(BuildContext context) {
    final isProcessing = prepareMediaState is PrepareMediaInProgress;

    return Scaffold(
      backgroundColor: AppColors.bgColor,
      body: SafeArea(
        child: Column(
          children: [
            CustomTabletStepHeader(
              title: 'Create Listing',
              currentStep: currentStep,
              totalSteps: totalSteps,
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
                              // Preview of the recorded/picked video
                              if (videoPath != null) ...[
                                AppVideoPlayer(
                                  videoPath: videoPath,
                                  height: 260.sp,
                                ),
                                if (prepareMediaState is PrepareMediaInProgress)
                                  MediaProcessingBar(
                                    label:
                                        (prepareMediaState
                                                as PrepareMediaInProgress)
                                            .label,
                                    percent:
                                        (prepareMediaState
                                                as PrepareMediaInProgress)
                                            .percent,
                                  ),
                                SizedBox(height: 24.sp),
                              ],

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
                                        onPressed:
                                            isProcessing
                                                ? null
                                                : onPickFromLibrary,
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
                                onPressed: isProcessing ? null : onRecordVideo,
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

                              if (prepareMediaState is PrepareMediaInProgress)
                                MediaProcessingBar(
                                  label:
                                      (prepareMediaState
                                              as PrepareMediaInProgress)
                                          .label,
                                  percent:
                                      (prepareMediaState
                                              as PrepareMediaInProgress)
                                          .percent,
                                ),

                              if (uploadState is ListingUploadSigning)
                                const MediaProcessingBar(
                                  label: 'Preparing secure upload',
                                  percent: 10,
                                ),
                              if (uploadState is ListingUploadInProgress)
                                MediaProcessingBar(
                                  label:
                                      (uploadState as ListingUploadInProgress)
                                          .status,
                                  percent:
                                      (uploadState as ListingUploadInProgress)
                                          .percent,
                                ),

                              if (uploadState is! ListingUploadInitial) ...[
                                SizedBox(height: 20.sp),
                                CreateListingContinueButton(
                                  isBusy:
                                      uploadState is ListingUploadSigning ||
                                      uploadState is ListingUploadInProgress,
                                  isFailed: uploadState is ListingUploadFailure,
                                  onContinue: onContinue,
                                  onRetry: onRetryUpload,
                                ),
                              ],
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
}
