import 'package:cell_it/configs/color/colors.dart';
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

  const AnalyzingVideoScreen({super.key, required this.videoPath});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AnalyzeVideoBloc()..add(AnalyzeVideoRequested(videoPath: videoPath)),
      child: BlocConsumer<AnalyzeVideoBloc, AnalyzeVideoState>(
        listener: (context, state) {
          if (state is AnalyzeVideoSuccess) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => ReviewDetailsScreen(
                  data: state.data,
                  videoPath: state.videoPath,
                ),
              ),
            );
          } else if (state is AnalyzeVideoFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to analyze video: ${state.message}')),
            );
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: AppColors.bgColor,
            appBar: const CustomStepAppBar(
              title: 'Analyzing Video',
              currentStep: 2,
              totalSteps: 4,
            ),
            body: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  children: [
                    // Real video player using the picked local file
                    AppVideoPlayer(videoPath: videoPath),

                    SizedBox(height: 20.h),

                    // Show loading extraction card while processing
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
        },
      ),
    );
  }
}
