import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_state.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/app_bar_action.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/image_header.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/my_ad_info_card.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/my_ad_options_bottom_sheet.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/tab_bar_delegate.dart';

class MobileMyAdDetailView extends StatelessWidget {
  final MyAdModel ad;
  final TabController tabController;
  final List<String> tabs;
  final VoidCallback onNavigateToEdit;
  final VoidCallback onPromote;
  final VoidCallback onShare;
  final VoidCallback onPause;
  final VoidCallback onReactivate;
  final VoidCallback onMarkSold;
  final VoidCallback onDelete;
  final Widget Function(
    int index,
    MyAdModel ad,
    MyAdDetailResponseModel? detailResponse,
  ) buildTabBody;
  final Widget Function(int index, MyAdModel ad) buildRejectedTabBody;

  const MobileMyAdDetailView({
    super.key,
    required this.ad,
    required this.tabController,
    required this.tabs,
    required this.onNavigateToEdit,
    required this.onPromote,
    required this.onShare,
    required this.onPause,
    required this.onReactivate,
    required this.onMarkSold,
    required this.onDelete,
    required this.buildTabBody,
    required this.buildRejectedTabBody,
  });

  @override
  Widget build(BuildContext context) {
    if (ad.status == 'rejected' || ad.status == 'pending') {
      return _buildStatusBasedLayout(context);
    }
    return _buildStandardLayout(context);
  }

  Widget _buildStandardLayout(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, true);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: null,
        body: BlocBuilder<MyAdDetailBloc, MyAdDetailState>(
          builder: (context, state) {
            MyAdDetailResponseModel? detailResponse;
            if (state is MyAdDetailLoaded) {
              detailResponse = state.detail;
            }

            return NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                SliverAppBar(
                  actionsPadding: EdgeInsets.only(right: 16.sp),
                  pinned: true,
                  backgroundColor: AppColors.whiteColor,
                  elevation: 0,
                  leading: GestureDetector(
                    onTap: () => Navigator.pop(context, true),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Image.asset(
                        AppImages.arrowleft,
                        height: 24.sp,
                        width: 24.sp,
                      ),
                    ),
                  ),
                  actions: [
                    AppBarAction(
                      imagePath: AppImages.boster,
                      bg: AppColors.boosterColor,
                      onTap: onPromote,
                    ),
                    SizedBox(width: 8.sp),
                    AppBarAction(
                      imagePath: AppImages.editAd,
                      imageColor: AppColors.stepperTextColor,
                      bg: AppColors.containercolor,
                      onTap: onNavigateToEdit,
                    ),
                    SizedBox(width: 8.sp),
                    AppBarAction(
                      imagePath: AppImages.share,
                      bg: AppColors.containerColor,
                      isBgSolid: true,
                      onTap: onShare,
                    ),
                    SizedBox(width: 8.sp),
                    AppBarAction(
                      imagePath: AppImages.threedots,
                      bg: AppColors.cardLightTextColor,
                      isBgSolid: true,
                      onTap: () {
                        MyAdOptionsBottomSheet.show(
                          context: context,
                          onEdit: onNavigateToEdit,
                          onPromote: onPromote,
                          onPause: onPause,
                          onReactivate: onReactivate,
                          onMarkSold: onMarkSold,
                          onDelete: onDelete,
                        );
                      },
                    ),
                    SizedBox(width: 8.sp),
                  ],
                ),
              ],
              body: CustomScrollView(
                slivers: [
                  // Image Header (Video Player / Cover)
                  SliverToBoxAdapter(
                    child: Container(
                      color: AppColors.whiteColor,
                      padding: EdgeInsets.symmetric(horizontal: 16.sp),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12.r),
                        child: SizedBox(
                          height: 201.sp,
                          width: double.infinity,
                          child: ImageHeader(
                            imageUrl: ad.imageUrl,
                            videoUrl: (detailResponse?.data?.videoUrl != null &&
                                    detailResponse!.data!.videoUrl!
                                        .trim()
                                        .isNotEmpty)
                                ? detailResponse.data!.videoUrl
                                : ad.videoUrl,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 10.sp)),
                  // Info Card (Price, status, title, location, date)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.sp),
                      child: MyAdInfoCard(
                        ad: ad,
                        detailResponse: detailResponse,
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 10.sp)),
                  // Sticky tab bar
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: 16.sp),
                    sliver: SliverPersistentHeader(
                      pinned: true,
                      delegate: TabBarDelegate(
                        tabBar: TabBar(
                          controller: tabController,
                          isScrollable: true,
                          tabAlignment: TabAlignment.start,
                          padding: EdgeInsets.symmetric(horizontal: 16.sp),
                          labelPadding: EdgeInsets.symmetric(horizontal: 14.sp),
                          indicator: UnderlineTabIndicator(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(99.r),
                            ),
                            borderSide: BorderSide(
                              color: AppColors.stepperTextColor,
                              width: 2.0,
                            ),
                            insets: EdgeInsets.symmetric(horizontal: -4.sp),
                          ),
                          labelColor: AppColors.stepperTextColor,
                          unselectedLabelColor: AppColors.cardLightTextColor,
                          labelStyle: AppTextStyles.cardText2.copyWith(
                            color: AppColors.stepperTextColor,
                          ),
                          unselectedLabelStyle: AppTextStyles.cardText2.copyWith(
                            color: AppColors.TabColor,
                          ),
                          dividerColor: AppColors.borderOutlineColor,
                          dividerHeight: 1,
                          tabs: tabs
                              .map((t) => Tab(text: t, height: 40.sp))
                              .toList(),
                        ),
                      ),
                    ),
                  ),
                  // Tab body
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: 10.sp),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: buildTabBody(
                          tabController.index,
                          ad,
                          detailResponse,
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 40.sp)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatusBasedLayout(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, true);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: AppBar(
          backgroundColor: AppColors.bgColor,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: AppColors.titleTextColor),
            onPressed: () => Navigator.pop(context, true),
          ),
          actions: [
            AppBarAction(
              imagePath: AppImages.editAd,
              bg: AppColors.containercolor,
              isBgSolid: true,
              onTap: onNavigateToEdit,
            ),
            if (ad.status == 'pending') ...[
              SizedBox(width: 8.sp),
              AppBarAction(
                imagePath: AppImages.click,
                bg: AppColors.bannerColor1,
                isBgSolid: true,
                onTap: () {},
              ),
            ],
            SizedBox(width: 16.sp),
          ],
        ),
        body: BlocBuilder<MyAdDetailBloc, MyAdDetailState>(
          builder: (context, state) {
            MyAdDetailResponseModel? detailResponse;
            if (state is MyAdDetailLoaded) {
              detailResponse = state.detail;
            }

            return ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 8.sp),
              children: [
                // 1. Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: SizedBox(
                    height: 220.sp,
                    child: ImageHeader(
                      imageUrl: ad.imageUrl,
                      videoUrl: (detailResponse?.data?.videoUrl != null &&
                              detailResponse!.data!.videoUrl!.trim().isNotEmpty)
                          ? detailResponse.data!.videoUrl
                          : ad.videoUrl,
                    ),
                  ),
                ),
                SizedBox(height: 16.sp),

                // 2. Title Block / Info Card
                MyAdInfoCard(ad: ad, detailResponse: detailResponse),
                SizedBox(height: 12.sp),

                // 3. Status Banner
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.sp,
                    vertical: 12.sp,
                  ),
                  decoration: BoxDecoration(
                    color: ad.status == 'pending'
                        ? AppColors.bannerColor
                        : AppColors.bannerColor1,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        ad.status == 'pending'
                            ? Icons.info_outline
                            : Icons.warning_amber_rounded,
                        color: ad.status == 'pending'
                            ? AppColors.orangeColor
                            : AppColors.redColor1,
                        size: 20.sp,
                      ),
                      SizedBox(width: 8.sp),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (ad.status == 'rejected') ...[
                              Text(
                                ad.rejectionTitle ?? 'Policy Violation',
                                style: AppTextStyles.title2.copyWith(
                                  color: AppColors.redColor1,
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 2.sp),
                            ],
                            Text(
                              ad.status == 'pending'
                                  ? 'Ads are reviewed within 2–6 hours. You\'ll get a notification when approved.'
                                  : (ad.rejectionReason ??
                                      'Prohibited item — firearms accessories not allowed'),
                              style: AppTextStyles.descriptions.copyWith(
                                color: ad.status == 'pending'
                                    ? AppColors.orangeColor
                                    : AppColors.redColor1,
                                fontSize: 12.sp,
                                fontWeight: ad.status == 'pending'
                                    ? FontWeight.w500
                                    : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12.sp),

                // 4. Tabs
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: TabBar(
                    controller: tabController,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    padding: EdgeInsets.zero,
                    labelPadding: EdgeInsets.symmetric(horizontal: 16.sp),
                    indicator: UnderlineTabIndicator(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(99.r),
                      ),
                      borderSide: BorderSide(
                        color: AppColors.stepperTextColor,
                        width: 2.0,
                      ),
                      insets: EdgeInsets.symmetric(horizontal: -4.sp),
                    ),
                    labelColor: AppColors.stepperTextColor,
                    unselectedLabelColor: AppColors.cardLightTextColor,
                    labelStyle: AppTextStyles.descriptions2.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.sp,
                    ),
                    unselectedLabelStyle: AppTextStyles.descriptions.copyWith(
                      fontWeight: FontWeight.w500,
                      fontSize: 13.sp,
                    ),
                    dividerColor: Colors.transparent,
                    tabs: const [
                      Tab(text: 'Overview', height: 44),
                      Tab(text: 'Details', height: 44),
                    ],
                  ),
                ),
                SizedBox(height: 12.sp),

                // 5. Tab Body
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: buildRejectedTabBody(tabController.index, ad),
                ),
                SizedBox(height: 40.sp),
              ],
            );
          },
        ),
      ),
    );
  }
}
