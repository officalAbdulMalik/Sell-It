import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/core/di/injection_container.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_details_tab.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_info_card.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_overview_tab.dart';
// import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_photos_tab.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_tab_bar.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/app_video_player.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_step_app_bar.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_bottom_button.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/video_player_placeholder.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_published_success_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/analyze_video_bloc.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/analyze_video_event.dart';
import 'package:cell_it/features/create_ad/presentation/bloc/analyze_video_state.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_tablet_step_header.dart';
import 'package:cell_it/core/utils/responsive.dart';

class AdPreviewScreen extends StatefulWidget {
  /// When provided, shows the real user video.
  final String? videoPath;
  final BuybackAnalyzeResponseModel data;

  /// Storage key of the already-uploaded thumbnail (not a URL).
  final String? Function() getThumbnailKey;
  final String? city;
  final String? address;
  final double? lat;
  final double? lng;

  const AdPreviewScreen({
    super.key,
    this.videoPath,
    required this.data,
    required this.getThumbnailKey,
    this.city,
    this.address,
    this.lat,
    this.lng,
  });

  @override
  State<AdPreviewScreen> createState() => _AdPreviewScreenState();
}

class _AdPreviewScreenState extends State<AdPreviewScreen> {
  late final AnalyzeVideoBloc _bloc;
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _bloc = AnalyzeVideoBloc();
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  void _publish() {
    final key = widget.getThumbnailKey();
    if (key == null || key.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Thumbnail is still uploading. Please wait a moment...',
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
      PublishListingRequested(data: widget.data, thumbnailKey: key),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      child: BlocProvider(
        create: (context) => sl<AnalyzeVideoBloc>(),
        child: BlocConsumer<AnalyzeVideoBloc, AnalyzeVideoState>(
          bloc: _bloc,
          listener: (context, state) {
            if (state is PublishListingSuccess) {
              // Show the centered success dialog; it handles navigation itself.
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => AdPublishedSuccessDialog(
                  adTitle: widget.data.title,
                ),
              );
            } else if (state is PublishListingFailure) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            final isLoading = state is PublishListingLoading;
            if (Responsive.isTablet(context)) {
              return _buildTabletLayout(isLoading, context);
            }
            return _buildMobileLayout(isLoading, context);
          },
        ),
      ),
    );
  }

  Widget _buildTabletLayout(bool isLoading, BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      body: SafeArea(
        child: Column(
          children: [
            CustomTabletStepHeader(
              title: 'Preview Listing',
              currentStep: 4,
              totalSteps: 4,
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 33.sp,
                    vertical: 24.sp,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left Column: Video & Tabs
                      Expanded(
                        flex: 12,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (widget.videoPath != null)
                              AppVideoPlayer(
                                videoPath: widget.videoPath!,
                                height: 280.sp,
                              )
                            else
                              VideoPlayerPlaceholder(
                                imagePath: AppImages.gradientCar,
                                progress: 0.25,
                                timeText: '0:36 / 3:47',
                              ),
                            SizedBox(height: 16.sp),
                            AdPreviewTabBar(
                              selectedIndex: _selectedTabIndex,
                              onTabChanged: (index) =>
                                  setState(() => _selectedTabIndex = index),
                            ),
                            SizedBox(height: 16.sp),
                            if (_selectedTabIndex == 0)
                              AdPreviewOverviewTab(data: widget.data),
                            if (_selectedTabIndex == 1)
                              AdPreviewDetailsTab(data: widget.data),
                            // if (_selectedTabIndex == 2)
                            //   AdPreviewPhotosTab(data: widget.data),
                            SizedBox(height: 60.sp),
                          ],
                        ),
                      ),
                      SizedBox(width: 24.sp),
                      // Right Column: Details & Publish Button
                      Expanded(
                        flex: 10,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AdPreviewInfoCard(
                              data: widget.data,
                              city: widget.city,
                              address: widget.address,
                            ),
                            SizedBox(height: 16.sp),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: isLoading
                                    ? null
                                    : () {
                                        context.read<AnalyzeVideoBloc>().add(
                                          PublishListingRequested(
                                            data: widget.data,
                                            thumbnailKey:
                                                widget.getThumbnailKey() ?? '',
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
                                  padding:
                                      EdgeInsets.symmetric(vertical: 18.sp),
                                  elevation: 0,
                                ),
                                child: isLoading
                                    ? const SizedBox(
                                        height: 22,
                                        width: 22,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        'Publish',
                                        style: AppTextStyles.buttonText4
                                            .copyWith(
                                              color: Colors.white,
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                              ),
                            ),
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
            padding: EdgeInsets.fromLTRB(16.sp, 16.sp, 16.sp, 200.sp),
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
                SizedBox(height: 16.sp),
                AdPreviewInfoCard(data: widget.data),
                SizedBox(height: 10.sp),
                AdPreviewTabBar(
                  selectedIndex: _selectedTabIndex,
                  onTabChanged: (index) =>
                      setState(() => _selectedTabIndex = index),
                ),
                SizedBox(height: 16.sp),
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
                      PublishListingRequested(
                        data: widget.data,
                        thumbnailKey: widget.getThumbnailKey() ?? '',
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
