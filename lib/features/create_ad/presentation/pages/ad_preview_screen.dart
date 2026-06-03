import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_details_tab.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_info_card.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_overview_tab.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_photos_tab.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_tab_bar.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/app_video_player.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_step_app_bar.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_bottom_button.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/video_player_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdPreviewScreen extends StatefulWidget {
  /// When provided, shows the real user video. Otherwise falls back to a
  /// static image placeholder (useful for demo / deep-link navigation).
  final String? videoPath;

  const AdPreviewScreen({super.key, this.videoPath});

  @override
  State<AdPreviewScreen> createState() => _AdPreviewScreenState();
}

class _AdPreviewScreenState extends State<AdPreviewScreen> {
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: const CustomStepAppBar(title: '', currentStep: 4, totalSteps: 4),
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

                const AdPreviewInfoCard(),
                SizedBox(height: 10.h),

                AdPreviewTabBar(
                  selectedIndex: _selectedTabIndex,
                  onTabChanged: (index) =>
                      setState(() => _selectedTabIndex = index),
                ),
                SizedBox(height: 16.h),

                if (_selectedTabIndex == 0) const AdPreviewOverviewTab(),
                if (_selectedTabIndex == 1) const AdPreviewDetailsTab(),
                if (_selectedTabIndex == 2) const AdPreviewPhotosTab(),
              ],
            ),
          ),

          ReviewBottomButton(label: 'Publish', onPressed: () {}),
        ],
      ),
    );
  }
}
