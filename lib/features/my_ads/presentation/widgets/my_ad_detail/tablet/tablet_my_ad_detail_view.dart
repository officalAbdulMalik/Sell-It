import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/seller_profile_card.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_state.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/app_bar_action.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/image_header.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/my_ad_info_card.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/my_ad_tablet_options_menu.dart';

class TabletMyAdDetailView extends StatelessWidget {
  final MyAdModel ad;
  final TabController tabController;
  final List<String> tabs;
  final VoidCallback? onBackTap;
  final VoidCallback onNavigateToEdit;
  final VoidCallback onPromote;
  final VoidCallback onShare;
  final VoidCallback onPause;
  final VoidCallback onReactivate;
  final VoidCallback onMarkSold;
  final VoidCallback onDelete;
  final String Function(String? isoString) formatDate;
  final Widget Function(
    int index,
    MyAdModel ad,
    MyAdDetailResponseModel? detailResponse,
  ) buildTabBody;
  final Widget Function(int index, MyAdModel ad) buildRejectedTabBody;

  const TabletMyAdDetailView({
    super.key,
    required this.ad,
    required this.tabController,
    required this.tabs,
    this.onBackTap,
    required this.onNavigateToEdit,
    required this.onPromote,
    required this.onShare,
    required this.onPause,
    required this.onReactivate,
    required this.onMarkSold,
    required this.onDelete,
    required this.formatDate,
    required this.buildTabBody,
    required this.buildRejectedTabBody,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        backgroundColor: AppColors.whiteColor,
        elevation: 0,
        leading: IconButton(
          icon: Image.asset(AppImages.arrowleft, height: 24.sp, width: 24.sp),
          onPressed: () {
            if (onBackTap != null) {
              onBackTap!();
            } else if (Navigator.canPop(context)) {
              Navigator.pop(context, true);
            }
          },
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
          Builder(
            builder: (buttonCtx) {
              return AppBarAction(
                imagePath: AppImages.threedots,
                bg: AppColors.cardLightTextColor,
                isBgSolid: true,
                onTap: () {
                  MyAdTabletOptionsMenu.show(
                    context: context,
                    buttonContext: buttonCtx,
                    onEdit: onNavigateToEdit,
                    onPromote: onPromote,
                    onPause: onPause,
                    onReactivate: onReactivate,
                    onMarkSold: onMarkSold,
                    onDelete: onDelete,
                  );
                },
              );
            },
          ),
          SizedBox(width: 8.sp),
        ],
      ),
      body: BlocBuilder<MyAdDetailBloc, MyAdDetailState>(
        builder: (context, state) {
          MyAdDetailResponseModel? detailResponse;
          if (state is MyAdDetailLoaded) {
            detailResponse = state.detail;
          }
          return _buildTabletBody(context, ad, detailResponse);
        },
      ),
    );
  }

  Widget _buildTabletBody(
    BuildContext context,
    MyAdModel ad,
    MyAdDetailResponseModel? detailResponse,
  ) {
    final isRejectedOrPending =
        ad.status == 'rejected' || ad.status == 'pending';

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 10.sp),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: SizedBox(
                    height: 280.sp,
                    width: double.infinity,
                    child: ImageHeader(
                      imageUrl: ad.imageUrl,
                      videoUrl: (detailResponse?.data?.videoUrl != null &&
                              detailResponse!.data!.videoUrl!.trim().isNotEmpty)
                          ? detailResponse.data!.videoUrl
                          : ad.videoUrl,
                    ),
                  ),
                ),
                SizedBox(height: 12.sp),
                Container(
                  height: 40.sp,
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(8.r),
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
                        width: 2.5,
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
                    tabs: tabs.map((t) => Tab(text: t, height: 40.sp)).toList(),
                  ),
                ),
                SizedBox(height: 12.sp),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: isRejectedOrPending
                      ? buildRejectedTabBody(tabController.index, ad)
                      : buildTabBody(tabController.index, ad, detailResponse),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.sp),
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MyAdInfoCard(
                  ad: ad,
                  detailResponse: detailResponse,
                  isTablet: true,
                ),
                SizedBox(height: 10.sp),
                SellerProfileCard(
                  userName: detailResponse?.data?.user?.name ?? 'Unknown User',
                  memberSince: formatDate(
                    detailResponse?.data?.user?.createdAt,
                  ),
                  listingCount: detailResponse?.data?.user?.adsCount ?? 0,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
