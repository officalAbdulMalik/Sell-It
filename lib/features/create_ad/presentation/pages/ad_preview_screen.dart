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
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/navigation/presentation/pages/main_navigation_screen.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/analyze_video_bloc.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/analyze_video_event.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/analyze_video_state.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_tablet_step_header.dart';

class AdPreviewScreen extends StatefulWidget {
  /// When provided, shows the real user video.
  final String? videoPath;
  final BuybackAnalyzeResponseModel data;
  final String? Function() getThumbnailUrl;
  final String? city;
  final String? address;
  final double? lat;
  final double? lng;

  const AdPreviewScreen({
    super.key,
    this.videoPath,
    required this.data,
    required this.getThumbnailUrl,
    this.city,
    this.address,
    this.lat,
    this.lng,
  });

  @override
  State<AdPreviewScreen> createState() => _AdPreviewScreenState();
}

class _AdPreviewScreenState extends State<AdPreviewScreen> {
  int _selectedTabIndex = 0;
  bool _isPublishing = false;

  void _publish() {
    final url = widget.getThumbnailUrl();
    if (url == null || url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Uploading thumbnail, please wait...',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.only(
            bottom: MediaQuery.of(context).size.height - 200,
            left: 20,
            right: 20,
          ),
        ),
      );
      return;
    }

    context.read<AnalyzeVideoBloc>().add(
      UpdateAssessmentRequested(data: widget.data, thumbnailUrl: url),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      child: BlocProvider(
        create: (context) => AnalyzeVideoBloc(),
        child: BlocConsumer<AnalyzeVideoBloc, AnalyzeVideoState>(
          listener: (context, state) {
            if (state is UpdateAssessmentSuccess) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) =>
                      const MainNavigationScreen(initialIndex: 0),
                ),
                (route) => false,
              );
            } else if (state is UpdateAssessmentFailure) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            final isLoading = state is UpdateAssessmentLoading;
            if (Responsive.isTablet(context)) {
              return Scaffold(
                backgroundColor: AppColors.bgColor,
                body: _buildTabletLayout(isLoading, context),
              );
            }
            return _buildMobileLayout(isLoading, context);
          },
        ),
      ),
    );
  }

  Widget _buildTabletLayout(bool isLoading, BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1000),
        decoration: const BoxDecoration(color: AppColors.bgColor),
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: CustomTabletStepHeader(
                title: 'Preview Ad',
                currentStep: 4,
                totalSteps: 4,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 33.w,
                    vertical: 40.h,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left Column: Video & Publish Button
                      Expanded(
                        flex: 10,
                        child: Column(
                          children: [
                            if (widget.videoPath != null)
                              AppVideoPlayer(
                                videoPath: widget.videoPath!,
                                height: 400.h,
                              )
                            else
                              VideoPlayerPlaceholder(
                                imagePath: AppImages.gradientCar,
                                progress: 0.25,
                                timeText: '0:36 / 3:47',
                              ),
                            SizedBox(height: 32.h),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: isLoading
                                    ? null
                                    : () {
                                        context.read<AnalyzeVideoBloc>().add(
                                          UpdateAssessmentRequested(
                                            data: widget.data,
                                            thumbnailUrl:
                                                widget.getThumbnailUrl() ?? '',
                                            city: widget.city,
                                            address: widget.address,
                                            lat: widget.lat,
                                            lng: widget.lng,
                                          ),
                                        );
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.stepperTextColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  padding: EdgeInsets.symmetric(vertical: 24.h),
                                ),
                                child: isLoading
                                    ? const CircularProgressIndicator(
                                        color: Colors.white,
                                      )
                                    : Text(
                                        'Publish',
                                        style: AppTextStyles.buttonText4
                                            .copyWith(
                                              color: Colors.white,
                                              fontSize: 16.sp,
                                            ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 32.w),
                      // Right Column: Details & Tabs
                      Expanded(
                        flex: 15,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AdPreviewInfoCard(data: widget.data),
                            SizedBox(height: 24.h),
                            AdPreviewTabBar(
                              selectedIndex: _selectedTabIndex,
                              onTabChanged: (index) =>
                                  setState(() => _selectedTabIndex = index),
                            ),
                            SizedBox(height: 24.h),
                            if (_selectedTabIndex == 0)
                              AdPreviewOverviewTab(data: widget.data),
                            if (_selectedTabIndex == 1)
                              AdPreviewDetailsTab(data: widget.data),
                          ],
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

  Widget _buildMobileLayout(bool isLoading, BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: CustomStepAppBar(
        title: '',
        currentStep: 4,
        totalSteps: 4,
        onBackPressed: () {
          Navigator.pop(context);
        },
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 200.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                if (_selectedTabIndex == 0)
                  AdPreviewOverviewTab(data: widget.data),
                if (_selectedTabIndex == 1)
                  AdPreviewDetailsTab(data: widget.data),
                // if (_selectedTabIndex == 2)
                //   AdPreviewPhotosTab(data: widget.data),
              ],
            ),
          ),
          ReviewBottomButton(
            label: 'Publish',
            isLoading: isLoading,
            onPressed: isLoading
                ? () {}
                : () {
                    print('=== PUBLISH BUTTON CLICKED ===');
                    context.read<AnalyzeVideoBloc>().add(
                      UpdateAssessmentRequested(
                        data: widget.data,
                        thumbnailUrl: widget.getThumbnailUrl() ?? '',
                        city: widget.city,
                        address: widget.address,
                        lat: widget.lat,
                        lng: widget.lng,
                      ),
                    );
                  },
          ),
        ],
      ),
    );
  }
}
