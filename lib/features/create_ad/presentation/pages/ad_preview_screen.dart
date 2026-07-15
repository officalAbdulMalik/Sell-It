import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_details_tab.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_info_card.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_overview_tab.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_photos_tab.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_tab_bar.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/app_video_player.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_step_app_bar.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_bottom_button.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/video_player_placeholder.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/leave_ad_creation_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/analyze_video_bloc.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/analyze_video_event.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/analyze_video_state.dart';
import 'package:cell_it/features/navigation/presentation/pages/main_navigation_screen.dart';

class AdPreviewScreen extends StatefulWidget {
  /// When provided, shows the real user video. Otherwise falls back to a
  /// static image placeholder (useful for demo / deep-link navigation).
  final String? videoPath;
  final AnalyzeVideoResponseModel data;
  final List<String> deletedImages;
  final List<String> newImages;

  const AdPreviewScreen({
    super.key, 
    this.videoPath, 
    required this.data,
    this.deletedImages = const [],
    this.newImages = const [],
  });

  @override
  State<AdPreviewScreen> createState() => _AdPreviewScreenState();
}

class _AdPreviewScreenState extends State<AdPreviewScreen> {
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AnalyzeVideoBloc(),
      child: BlocConsumer<AnalyzeVideoBloc, AnalyzeVideoState>(
        listener: (context, state) {
          if (state is UpdateAssessmentSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            // Navigate back to home or show success dialog
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => const MainNavigationScreen(initialIndex: 0),
              ),
              (route) => false,
            );
          } else if (state is UpdateAssessmentFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is UpdateAssessmentLoading;
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) return;
              showDialog(
                context: context,
                builder: (context) => LeaveAdCreationDialog(
                  data: widget.data,
                  videoPath: widget.videoPath,
                ),
              );
            },
            child: Scaffold(
              backgroundColor: AppColors.bgColor,
              appBar: CustomStepAppBar(
                title: '',
                currentStep: 4,
                totalSteps: 4,
                onBackPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => LeaveAdCreationDialog(
                      data: widget.data,
                      videoPath: widget.videoPath,
                    ),
                  );
                },
              ),
            body: Stack(
              children: [
                SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 100.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Use real player when a videoPath is available
                      if (widget.videoPath != null)
                        AppVideoPlayer(videoPath: widget.videoPath!)
                      else
                        VideoPlayerPlaceholder(
                          imagePath: AppImages.gradientCar,
                          progress: 0.25,
                          timeText: '0:36 / 3:47',
                        ),

                      SizedBox(height: 16.h),

                      AdPreviewInfoCard(data: widget.data),
                      SizedBox(height: 10.h),

                      AdPreviewTabBar(
                        selectedIndex: _selectedTabIndex,
                        onTabChanged: (index) =>
                            setState(() => _selectedTabIndex = index),
                      ),
                      SizedBox(height: 16.h),

                      if (_selectedTabIndex == 0) AdPreviewOverviewTab(data: widget.data),
                      if (_selectedTabIndex == 1) AdPreviewDetailsTab(data: widget.data),
                      if (_selectedTabIndex == 2) AdPreviewPhotosTab(data: widget.data),
                    ],
                  ),
                ),

                ReviewBottomButton(
                  label: 'Publish',
                  isLoading: isLoading,
                  onPressed: isLoading
                      ? () {}
                      : () {
                          context.read<AnalyzeVideoBloc>().add(
                            UpdateAssessmentRequested(
                              data: widget.data,
                              deletedImages: widget.deletedImages,
                              newImages: widget.newImages,
                            ),
                          );
                        },
                ),
              ],
            ),
          ));
        },
      ),
    );
  }
}
