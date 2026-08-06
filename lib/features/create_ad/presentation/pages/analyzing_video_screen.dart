import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/utils/responsive.dart';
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

class AnalyzingVideoScreen extends StatelessWidget {
  /// The local file path of the video picked by the user.
  final String videoPath;

  /// Extra images picked by the user (sent alongside the 6 extracted frames).
  final List<String> imagePaths;

  const AnalyzingVideoScreen({
    super.key,
    required this.videoPath,
    this.imagePaths = const [],
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AnalyzeVideoBloc()
        ..add(
          AnalyzeVideoRequested(videoPath: videoPath, imagePaths: imagePaths),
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
                content: Text('Failed to analyze video: ${state.message}'),
              ),
            );
          }
        },
        builder: (context, state) {
          if (Responsive.isTablet(context)) {
            return Scaffold(
              backgroundColor: const Color(0xFF222222),
              body: _buildTabletLayout(context, state),
            );
          }
          return _buildMobileLayout(context, state);
        },
      ),
    );
  }

  Widget _buildTabletLayout(BuildContext context, AnalyzeVideoState state) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1000),
        decoration: const BoxDecoration(color: AppColors.whiteColor),
        child: Column(
          children: [
            SafeArea(bottom: false, child: _buildTabletHeader(context)),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 100.w, vertical: 40.h),
                  child: Column(
                    children: [
                      // Video Player
                      AppVideoPlayer(videoPath: videoPath, height: 400.h),
                      SizedBox(height: 24.h),
                      // AI Extraction Card
                      if (state is AnalyzeVideoLoading || state is AnalyzeVideoInitial)
                        const AiExtractionCard(),
                      if (state is AnalyzeVideoProgressState)
                        AiExtractionCard(
                          percent: state.percent,
                          currentStep: state.currentStep,
                          statusMatrix: state.statusMatrix,
                        ),
                      SizedBox(height: 100.h),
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

  Widget _buildTabletHeader(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: AppColors.color1E1E1E, size: 24.sp),
            onPressed: () => Navigator.pop(context),
          ),
          Text(
            'Analyze Video',
            style: AppTextStyles.appBarTitle.copyWith(fontSize: 20.sp),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: const Color(0xFFE0E7FF),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              '2 / 4',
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

  Widget _buildMobileLayout(BuildContext context, AnalyzeVideoState state) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: const CustomStepAppBar(
        title: 'Analyze Video',
        currentStep: 2,
        totalSteps: 4,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            children: [
              AppVideoPlayer(videoPath: videoPath),
              SizedBox(height: 20.h),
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

