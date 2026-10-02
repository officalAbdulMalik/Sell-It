import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/features/ad_details/presentation/screens/image_gallery_screen.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_details_tab.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_info_card.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_overview_tab.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_photos_tab.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/ad_preview_tab_bar.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_bottom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/edit_ad/edit_ad_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/edit_ad/edit_ad_event.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/edit_ad/edit_ad_state.dart';

class EditAdPreviewScreen extends StatefulWidget {
  final BuybackAnalyzeResponseModel data;
  final String adId;
  final Map<String, dynamic> payload;

  const EditAdPreviewScreen({
    super.key,
    required this.data,
    required this.adId,
    required this.payload,
  });

  @override
  State<EditAdPreviewScreen> createState() => _EditAdPreviewScreenState();
}

class _EditAdPreviewScreenState extends State<EditAdPreviewScreen> {
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return BlocListener<EditAdBloc, EditAdState>(
      listener: (context, state) {
        if (state is EditAdSuccess) {
          final messenger = ScaffoldMessenger.of(context);
          messenger.clearSnackBars();
          messenger.showSnackBar(SnackBar(content: Text(state.message)));
          Navigator.of(context).pop(true);
        } else if (state is EditAdFailure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.error)));
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: AppBar(
          backgroundColor: AppColors.whiteColor,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: AppColors.blackColor,
              size: 20.sp,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: 30.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              (widget.payload['thumbnailUrl'] != null &&
                      widget.payload['thumbnailUrl'].toString().isNotEmpty)
                  ? Image.network(
                      widget.payload['thumbnailUrl'],
                      width: double.infinity,
                      height: 250.sp,
                      fit: BoxFit.cover,
                    )
                  : widget.data.localImagePaths.isNotEmpty
                  ? GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ImageGalleryScreen(
                              images: widget.data.localImagePaths,
                            ),
                          ),
                        );
                      },
                      child: Image.network(
                        widget.data.localImagePaths.first,
                        width: double.infinity,
                        height: 250.sp,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Container(
                      width: double.infinity,
                      height: 250.sp,
                      color: Colors.grey.shade300,
                      child: Icon(
                        Icons.image,
                        size: 50.sp,
                        color: Colors.grey.shade500,
                      ),
                    ),
              AdPreviewInfoCard(
                data: widget.data,
                city: widget.payload['city']?.toString(),
                address: widget.payload['address']?.toString(),
              ),
              AdPreviewTabBar(
                selectedIndex: _selectedTabIndex,
                onTabChanged: (index) =>
                    setState(() => _selectedTabIndex = index),
              ),
              if (_selectedTabIndex == 0)
                AdPreviewOverviewTab(data: widget.data),
              if (_selectedTabIndex == 1)
                AdPreviewDetailsTab(data: widget.data),
              if (_selectedTabIndex == 2) AdPreviewPhotosTab(data: widget.data),
              SizedBox(height: 32.sp),
              BlocBuilder<EditAdBloc, EditAdState>(
                builder: (context, state) {
                  final isLoading = state is EditAdLoading;
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.sp),
                    child: ReviewBottomButton(
                      label: isLoading ? 'Saving...' : 'Save',
                      isFixed: false,
                      onPressed: isLoading
                          ? () {}
                          : () {
                              // Guards the same fast-double-tap race fixed on
                              // EditAdScreen — two EditAdSuccess emissions
                              // would mount two identically-tagged SnackBar
                              // Heroes at once and crash.
                              if (context.read<EditAdBloc>().state
                                  is EditAdLoading) {
                                return;
                              }
                              context.read<EditAdBloc>().add(
                                EditAdSubmitted(
                                  adId: widget.adId,
                                  data: widget.payload,
                                ),
                              );
                            },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
