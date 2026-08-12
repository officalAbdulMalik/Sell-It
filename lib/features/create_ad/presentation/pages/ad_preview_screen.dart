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

class AdPreviewScreen extends StatefulWidget {
  /// When provided, shows the real user video.
  final String? videoPath;
  final BuybackAnalyzeResponseModel data;
  final String thumbnailUrl;
  final String? city;
  final String? address;
  final double? lat;
  final double? lng;

  const AdPreviewScreen({
    super.key,
    this.videoPath,
    required this.data,
    required this.thumbnailUrl,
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
    context.read<AnalyzeVideoBloc>().add(
      UpdateAssessmentRequested(
        data: widget.data,
        thumbnailUrl: widget.thumbnailUrl,
      ),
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
                backgroundColor: const Color(0xFF222222),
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
        decoration: const BoxDecoration(color: AppColors.whiteColor),
        child: Column(
          children: [
            SafeArea(bottom: false, child: _buildTabletHeader(context)),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 40.w,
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
                                            thumbnailUrl: widget.thumbnailUrl,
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

  Widget _buildTabletHeader(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: AppColors.color1E1E1E,
              size: 24.sp,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          Text(
            'Preview Ad',
            style: AppTextStyles.appBarTitle.copyWith(fontSize: 20.sp),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: const Color(0xFFE0E7FF),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              '4 / 4',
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
                        thumbnailUrl: widget.thumbnailUrl,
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
