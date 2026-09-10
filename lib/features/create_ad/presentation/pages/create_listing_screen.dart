import 'dart:convert';

import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/core/di/injection_container.dart';
import 'package:cell_it/core/services/location_service.dart';
import 'package:cell_it/core/services/media/listing_upload_service.dart';
import 'package:cell_it/core/services/media/models/media_pipeline_result.dart';

import 'package:cell_it/features/create_ad/data/models/listing_upload_sign_response.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/prepare_media/prepare_media_bloc.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/prepare_media/prepare_media_event.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/prepare_media/prepare_media_state.dart';
import 'package:cell_it/features/create_ad/presentation/pages/analyzing_video_screen.dart';
// import 'package:cell_it/features/create_ad/presentation/pages/media_pipeline_test_screen.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/app_video_player.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_step_app_bar.dart';
import 'dart:io';
import 'package:dotted_border/dotted_border.dart'; // We'll need this for the dashed box!
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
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

/// Where the sign → upload handshake is at, driving the Continue button.
enum _UploadStage { idle, signing, uploading, ready, failed }

class _CreateListingScreenState extends State<CreateListingScreen> {
  final ImagePicker _picker = ImagePicker();

  /// Extra images picked by the user from the gallery.
  final List<String> _selectedImagePaths = [];

  /// Drives the on-device pipeline (compress, frames, audio) for the video
  /// that was just recorded or picked.
  late final PrepareMediaBloc _prepareMediaBloc;
  late final ListingUploadService _uploadService;

  /// Local path of the recorded/picked video, shown as a preview once set.
  String? _videoPath;

  MediaPipelineResult? _preparedMedia;
  ListingUploadSignResponse? _signResponse;
  _UploadStage _uploadStage = _UploadStage.idle;
  String _uploadStatus = '';
  int _uploadPercent = 0;

  @override
  void initState() {
    super.initState();
    _prepareMediaBloc = sl<PrepareMediaBloc>();
    _uploadService = sl<ListingUploadService>();
  }

  @override
  void dispose() {
    _prepareMediaBloc.close();
    super.dispose();
  }

  /// Kicks off the local pipeline for a freshly picked/recorded video and
  /// shows it in the preview above right away.
  void _processVideo(String videoPath) {
    setState(() {
      _videoPath = videoPath;
      _preparedMedia = null;
      _signResponse = null;
      _uploadStage = _UploadStage.idle;
      _uploadStatus = '';
      _uploadPercent = 0;
    });
    _prepareMediaBloc.add(PrepareMediaStarted(sourcePath: videoPath));
  }

  /// Once the local pipeline is ready: request pre-signed upload URLs, then
  /// push every file (frames, audio, video) straight to storage in parallel.
  Future<void> _runSignAndUpload(MediaPipelineResult media) async {
    setState(() {
      _preparedMedia = media;
      _uploadStage = _UploadStage.signing;
      _uploadStatus = 'Preparing secure upload';
      _uploadPercent = 10;
    });

    try {
      final token = TokenManager.instance.getToken() ?? '';
      final response = await http.post(
        Uri.parse(ApiUrl.listingUploadSign),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        // Video is deliberately left out here — it stays local through the
        // whole create-ad flow (preview, review, etc.) and is only uploaded
        // later, not as part of this initial sign+upload step.
        body: jsonEncode({
          'frameCount': 8,
          'includeAudio': true,
          'includeVideo': false,
        }),
      );
      debugPrint(
        '=== LISTING_UPLOAD_SIGN === Status: ${response.statusCode}',
      );
      debugPrint('=== LISTING_UPLOAD_SIGN === Body: ${response.body}');

      final decoded = jsonDecode(response.body);
      final signJson = decoded is Map && decoded['data'] is Map
          ? Map<String, dynamic>.from(decoded['data'] as Map)
          : Map<String, dynamic>.from(decoded as Map);
      final sign = ListingUploadSignResponse.fromJson(signJson);

      if (!mounted) return;
      setState(() {
        _signResponse = sign;
        _uploadStage = _UploadStage.uploading;
        _uploadStatus = 'Uploading audio & frames';
        _uploadPercent = 20;
      });

      await _uploadService.upload(
        media: media,
        sign: sign,
        // Video stays local through the whole flow for now — only audio
        // and frames go up at this step.
        includeVideo: false,
        onProgress: (progress, status) {
          if (!mounted) return;
          setState(() {
            _uploadPercent = (20 + (progress * 80)).toInt();
            _uploadStatus = status;
          });
        },
      );

      // Every file is in storage now. Log exactly what the next screen will
      // send to /api/listing/generate, before it actually sends it.
      debugPrint(
        '=== LISTING_UPLOAD_DONE === All files uploaded for adId: ${sign.adId}',
      );
      debugPrint(
        '=== LISTING_UPLOAD_DONE === Will call /listing/generate with: '
        '${jsonEncode({'adId': sign.adId, 'frameKeys': sign.frameKeys, 'thumbnailKey': sign.thumbnailKey, 'audioKey': sign.audioKey, 'videoKey': sign.videoKey})}',
      );

      if (!mounted) return;
      setState(() {
        _uploadStage = _UploadStage.ready;
        _uploadStatus = 'Ready';
        _uploadPercent = 100;
      });
    } catch (e) {
      debugPrint('=== LISTING_UPLOAD_EXCEPTION === $e');
      if (!mounted) return;
      setState(() {
        _uploadStage = _UploadStage.failed;
        _uploadStatus = 'Upload failed';
      });
    }
  }

  /// Continue tapped once the upload finished: hand the uploaded ad off to
  /// the existing AI analysis screen.
  Future<void> _continueToAnalysis() async {
    final videoPath = _videoPath;
    final sign = _signResponse;
    if (videoPath == null || sign == null) return;

    final locationDetails = await LocationService.getCurrentLocationDetails(
      promptPermission: false,
    );
    final location = locationDetails == null
        ? null
        : {
            'coordinates': [
              locationDetails['lng'],
              locationDetails['lat'],
            ],
            'city': locationDetails['city'],
            'address': locationDetails['address'],
          };

    if (!mounted) return;
    // pushReplacement, not push: this screen's own video preview keeps an
    // ExoPlayer decoder alive for the same file AnalyzingVideoScreen is
    // about to open a second player on. Two live decoders for one video
    // pushed the Android heap over its 256MB growth limit and crashed the
    // app with an OOM in ExoPlayer's playback thread. Replacing the route
    // disposes this screen's player before the next one is created.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => AnalyzingVideoScreen(
          adId: sign.adId,
          frameKeys: sign.frameKeys,
          thumbnailKey: sign.thumbnailKey,
          audioKey: sign.audioKey,
          videoKey: sign.videoKey,
          localVideoPath: videoPath,
          imagePaths: List.unmodifiable(_selectedImagePaths),
          location: location,
          deviceHints: const {'currency': 'PKR'},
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
        _processVideo(video.path);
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
        _processVideo(video.path);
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

  // Debug-only entry to the media pipeline test screen. Commented out so the
  // Continue button can take this spot at the bottom of the screen instead —
  // uncomment (and restore the import above) to bring it back.
  // Widget _buildPipelineTestEntry() {
  //   if (!kDebugMode) return const SizedBox.shrink();
  //
  //   return TextButton.icon(
  //     onPressed: () => Navigator.push(
  //       context,
  //       MaterialPageRoute(builder: (_) => const MediaPipelineTestScreen()),
  //     ),
  //     icon: Icon(
  //       Icons.science_outlined,
  //       size: 16.sp,
  //       color: AppColors.textColor7D828F,
  //     ),
  //     label: Text(
  //       'Media pipeline test',
  //       style: AppTextStyles.descriptions.copyWith(
  //         color: AppColors.textColor7D828F,
  //       ),
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _prepareMediaBloc,
      child: BlocConsumer<PrepareMediaBloc, PrepareMediaState>(
        listener: (context, state) {
          if (state is PrepareMediaReady) {
            _runSignAndUpload(state.result);
          } else if (state is PrepareMediaFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          if (Responsive.isTablet(context)) {
            return _buildTabletLayout(state);
          }
          return _buildMobileLayout(state);
        },
      ),
    );
  }

  /// Small "processing" row shown at the bottom of the screen while the
  /// local pipeline (compress, frames, audio) is running.
  Widget _buildProcessingBar(PrepareMediaInProgress state) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 8.sp),
      padding: EdgeInsets.symmetric(horizontal: 14.sp, vertical: 10.sp),
      decoration: BoxDecoration(
        color: AppColors.bgColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 16.sp,
            height: 16.sp,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.stepperTextColor,
            ),
          ),
          SizedBox(width: 10.sp),
          Expanded(
            child: Text(
              '${state.label}… ${state.percent}%',
              style: AppTextStyles.descriptions2.copyWith(
                color: AppColors.textColor7D828F,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Processing bar shown during background sign & parallel upload
  Widget _buildUploadProcessingBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 8.sp),
      padding: EdgeInsets.symmetric(horizontal: 14.sp, vertical: 10.sp),
      decoration: BoxDecoration(
        color: AppColors.bgColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 16.sp,
            height: 16.sp,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.stepperTextColor,
            ),
          ),
          SizedBox(width: 10.sp),
          Expanded(
            child: Text(
              _uploadStatus.isNotEmpty
                  ? '$_uploadStatus… ${_uploadPercent > 0 ? '$_uploadPercent%' : ''}'
                  : 'Uploading media files…',
              style: AppTextStyles.descriptions2.copyWith(
                color: AppColors.textColor7D828F,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Full-width "Continue" button shown once the local pipeline has finished
  /// preparing the video. It reflects [_uploadStage]: "Uploading media…" with
  /// spinner while running, "Continue" once ready.
  Widget _buildContinueButton() {
    final isBusy =
        _uploadStage == _UploadStage.signing ||
        _uploadStage == _UploadStage.uploading;
    final isFailed = _uploadStage == _UploadStage.failed;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isBusy
            ? null
            : isFailed
            ? () => _runSignAndUpload(_preparedMedia!)
            : _continueToAnalysis,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.stepperTextColor,
          disabledBackgroundColor: AppColors.stepperTextColor.withValues(
            alpha: 0.6,
          ),
          elevation: 0,
          padding: EdgeInsets.symmetric(vertical: 14.sp),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.r),
          ),
        ),
        child: isBusy
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 18.sp,
                    height: 18.sp,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 10.sp),
                  Text(
                    'Uploading media…',
                    style: AppTextStyles.buttonText4.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ],
              )
            : Text(
                isFailed ? 'Retry upload' : 'Continue',
                style: AppTextStyles.buttonText4.copyWith(
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  Widget _buildTabletLayout(PrepareMediaState state) {
    final isProcessing = state is PrepareMediaInProgress;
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
                              // Preview of the recorded/picked video
                              if (_videoPath != null) ...[
                                AppVideoPlayer(
                                  videoPath: _videoPath,
                                  height: 260.sp,
                                ),
                                if (state is PrepareMediaInProgress)
                                  _buildProcessingBar(state),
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
                                        onPressed: isProcessing
                                            ? null
                                            : _pickFromLibrary,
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
                                onPressed: isProcessing ? null : _recordVideo,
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
                              // _buildPipelineTestEntry(),
                              if (state is PrepareMediaInProgress) _buildProcessingBar(state),
                              if (_uploadStage == _UploadStage.signing ||
                                  _uploadStage == _UploadStage.uploading)
                                _buildUploadProcessingBar(),
                              if (_uploadStage != _UploadStage.idle) ...[
                                SizedBox(height: 20.sp),
                                _buildContinueButton(),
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

  Widget _buildMobileLayout(PrepareMediaState state) {
    final isProcessing = state is PrepareMediaInProgress;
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

            // Camera viewfinder placeholder until a video is recorded/picked,
            // then the recorded video plays back here instead.
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.sp),
                child: _videoPath != null
                    ? AppVideoPlayer(videoPath: _videoPath, height: double.infinity)
                    : Container(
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

            // ── Local processing indicator (bottom of screen) ───────────────
            if (state is PrepareMediaInProgress) _buildProcessingBar(state),
            if (_uploadStage == _UploadStage.signing ||
                _uploadStage == _UploadStage.uploading)
              _buildUploadProcessingBar(),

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
              onTap: isProcessing ? null : _recordVideo,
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

            // SizedBox(height: 14.sp),

            // Choose from library
            // TextButton.icon(
            //   onPressed: isProcessing ? null : _pickFromLibrary,
            //   icon: Image.asset(AppImages.upload, height: 15.sp, width: 14.sp),
            //   label: Text(
            //     'Choose from library',
            //     style: AppTextStyles.buttonText5,
            //   ),
            // ),
            // _buildPipelineTestEntry(),
            if (_uploadStage != _UploadStage.idle) ...[
              SizedBox(height: 12.sp),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.sp),
                child: _buildContinueButton(),
              ),
            ],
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
