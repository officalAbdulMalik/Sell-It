import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/core/di/injection_container.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/analyze_video_bloc.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/analyze_video_event.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/analyze_video_state.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ai_extraction_card.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/app_video_player.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_step_app_bar.dart';
import 'package:cell_it/features/create_ad/presentation/pages/review_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_tablet_step_header.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class AnalyzingVideoScreen extends StatelessWidget {
  /// Id of the ad the sign/upload step already created in storage.
  final String adId;
  final List<String> frameKeys;
  final String thumbnailKey;
  final String audioKey;
  final String videoKey;

  /// Local path of the compressed video, used only to preview it here.
  final String localVideoPath;

  /// Extra images picked by the user (sent alongside the 8 extracted frames).
  final List<String> imagePaths;

  final Map<String, dynamic>? location;
  final Map<String, dynamic>? deviceHints;

  const AnalyzingVideoScreen({
    super.key,
    required this.adId,
    required this.frameKeys,
    required this.thumbnailKey,
    required this.audioKey,
    required this.videoKey,
    required this.localVideoPath,
    this.imagePaths = const [],
    this.location,
    this.deviceHints,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<AnalyzeVideoBloc>()
        ..add(
          AnalyzeVideoRequested(
            adId: adId,
            frameKeys: frameKeys,
            thumbnailKey: thumbnailKey,
            audioKey: audioKey,
            videoKey: videoKey,
            localVideoPath: localVideoPath,
            imagePaths: imagePaths,
            location: location,
            deviceHints: deviceHints,
          ),
        ),
      child: BlocConsumer<AnalyzeVideoBloc, AnalyzeVideoState>(
        listener: (context, state) {
          if (state is AnalyzeVideoSuccess) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => ReviewDetailsScreen(
                  data: state.data,
                  videoPath: state.videoPath,
                  imagePaths: imagePaths,
                ),
              ),
            );
          } else if (state is AnalyzeVideoFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(context.l10n.failedToAnalyzeVideo(state.message)),
              ),
            );
          }
        },
        builder: (context, state) {
          if (Responsive.isTablet(context)) {
            return _buildTabletLayout(context, state);
          }
          return _buildMobileLayout(context, state);
        },
      ),
    );
  }

  Widget _buildTabletLayout(BuildContext context, AnalyzeVideoState state) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      body: SafeArea(
        child: Column(
          children: [
            CustomTabletStepHeader(
              title: context.l10n.analyzeVideo,
              currentStep: 2,
              totalSteps: 4,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(bottom: 32.sp),
                child: Center(
                  child: Container(
                    constraints: BoxConstraints(maxWidth: 680.sp),
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.sp,
                      vertical: 16.sp,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Video Player
                        AppVideoPlayer(
                          videoPath: localVideoPath,
                          height: 340.sp,
                        ),
                        SizedBox(height: 16.sp),
                        // AI Extraction Card
                        if (state is AnalyzeVideoLoading ||
                            state is AnalyzeVideoInitial)
                          const AiExtractionCard(),
                        if (state is AnalyzeVideoProgressState)
                          AiExtractionCard(
                            percent: state.percent,
                            currentStep: state.currentStep,
                            statusMatrix: state.statusMatrix,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, AnalyzeVideoState state) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: CustomStepAppBar(
        title: context.l10n.analyzeVideo,
        currentStep: 2,
        totalSteps: 4,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.sp),
          child: Column(
            children: [
              AppVideoPlayer(videoPath: localVideoPath),
              SizedBox(height: 20.sp),
              if (state is AnalyzeVideoLoading || state is AnalyzeVideoInitial)
                const AiExtractionCard(),
              if (state is AnalyzeVideoProgressState)
                AiExtractionCard(
                  percent: state.percent,
                  currentStep: state.currentStep,
                  statusMatrix: state.statusMatrix,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
