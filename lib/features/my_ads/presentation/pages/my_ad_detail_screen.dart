import 'dart:math';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_state.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';

// ── Stat data ─────────────────────────────────────────────────────────────────
class _StatData {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final String change;
  final bool isPositive;

  const _StatData({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.change,
    required this.isPositive,
  });
}

const List<_StatData> _analyticsStats = [
  _StatData(
    icon: Icons.remove_red_eye_outlined,
    iconColor: Color(0xFF4C6FFF),
    value: '12.4K',
    label: 'Total Views',
    change: '+12%',
    isPositive: true,
  ),
  _StatData(
    icon: Icons.ads_click_outlined,
    iconColor: Color(0xFF00B8D9),
    value: '8,920',
    label: 'Total Clicks',
    change: '+5%',
    isPositive: true,
  ),
  _StatData(
    icon: Icons.favorite_outline,
    iconColor: Color(0xFFFF3B30),
    value: '1,234',
    label: 'Total Saves',
    change: '-15%',
    isPositive: false,
  ),
  _StatData(
    icon: Icons.chat_bubble_outline,
    iconColor: Color(0xFF34C98A),
    value: '489',
    label: 'Total Chats',
    change: '+14%',
    isPositive: true,
  ),
  _StatData(
    icon: Icons.send_outlined,
    iconColor: Color(0xFF8B5CF6),
    value: '156',
    label: 'Total Leads',
    change: '-11%',
    isPositive: false,
  ),
  _StatData(
    icon: Icons.bar_chart_outlined,
    iconColor: Color(0xFFFF9500),
    value: '3.2%',
    label: 'Conv. Rate',
    change: '+30%',
    isPositive: true,
  ),
];

// Weekly chart data (Mon–Sun)
const List<double> _weeklyData = [120, 200, 170, 340, 500, 280, 150];
const List<String> _weekDays = [
  'Mon',
  'Tues',
  'Web',
  'Thurs',
  'Fri',
  'Sat',
  'Sun',
];

// ────────────────────────────────────────────────────────────────────────────
class MyAdDetailScreen extends StatefulWidget {
  final MyAdModel ad;

  const MyAdDetailScreen({super.key, required this.ad});

  @override
  State<MyAdDetailScreen> createState() => _MyAdDetailScreenState();
}

class _MyAdDetailScreenState extends State<MyAdDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late List<String> _tabs;

  @override
  void initState() {
    super.initState();
    if (widget.ad.status == 'rejected' || widget.ad.status == 'pending') {
      _tabs = ['Overview', 'Details', 'Photos'];
    } else {
      _tabs = ['Analytics', 'Overview', 'Details', 'Photos'];
    }
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = widget.ad;

    return BlocListener<MyAdDetailBloc, MyAdDetailState>(
      listener: (context, state) {
        if (state is MyAdDetailActionSuccess) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
          if (state.message.toLowerCase().contains('delete')) {
            Navigator.pop(context, true);
          }
        } else if (state is MyAdDetailActionError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: _buildMainContent(context, ad),
    );
  }

  Widget _buildMainContent(BuildContext context, MyAdModel ad) {
    if (ad.status == 'rejected' || ad.status == 'pending') {
      return _buildStatusBasedLayout(context, ad);
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, true);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        body: BlocBuilder<MyAdDetailBloc, MyAdDetailState>(
          builder: (context, state) {
            MyAdDetailResponseModel? detailResponse;
            if (state is MyAdDetailLoaded) {
              detailResponse = state.detail;
            }

            return NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                // ── Sliver app bar with image ──────────────────────────────────
                SliverAppBar(
                  pinned: true,
                  backgroundColor: AppColors.whiteColor,
                  elevation: 0,
                  leading: GestureDetector(
                    onTap: () => Navigator.pop(context, true),
                    child: Icon(
                      Icons.arrow_back,
                      size: 24.sp,
                      color: const Color(
                        0xFF6B7280,
                      ), // Match the subtle gray arrow from the image
                    ),
                  ),
                  actions: [
                    _AppBarAction(
                      icon: Icons.rocket_launch_outlined,
                      color: const Color(0xFFFF9500),
                      bg: const Color(0xFFFF9500),
                      onTap: () {},
                    ),
                    SizedBox(width: 8.w),
                    _AppBarAction(
                      icon: Icons.edit_outlined,
                      color: const Color(0xFF4C6FFF),
                      bg: const Color(0xFF4C6FFF),
                      onTap: () {},
                    ),
                    SizedBox(width: 8.w),
                    _AppBarAction(
                      icon: Icons.upload_outlined,
                      color: AppColors.whiteColor,
                      bg: AppColors.titleTextColor,
                      isBgSolid: true,
                      onTap: () {},
                    ),
                    SizedBox(width: 8.w),
                    _AppBarAction(
                      icon: Icons.more_vert,
                      color: AppColors.whiteColor,
                      bg: const Color(0xFF8B8E97),
                      isBgSolid: true,
                      onTap: () {
                        _showOptionsBottomSheet(context);
                      },
                    ),
                    SizedBox(width: 8.w),
                  ],
                ),
              ],
              body: CustomScrollView(
                slivers: [
                  // ── Image Header (Video Player / Cover) ──────────────────────
                  SliverToBoxAdapter(
                    child: Container(
                      color: AppColors.whiteColor,
                      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12.r),
                        child: SizedBox(
                          height: 220.h,
                          child: _ImageHeader(
                            imageUrl: ad.imageUrl,
                            videoUrl: detailResponse?.data?.videoUrl,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // ── Price + status + title + location ──────────────────────
                  SliverToBoxAdapter(
                    child: Container(
                      color: AppColors.whiteColor,
                      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Price row + badge
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  ad.price,
                                  style: AppTextStyles.title.copyWith(
                                    fontSize: 26.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.titleTextColor,
                                  ),
                                ),
                              ),
                              _ConditionBadge(
                                condition:
                                    detailResponse?.data?.status ?? ad.status,
                              ),
                            ],
                          ),
                          SizedBox(height: 4.h),
                          // Title
                          Text(
                            ad.title,
                            style: AppTextStyles.title2.copyWith(
                              color: AppColors.titleTextColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 15.sp,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          // Location row
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 14.sp,
                                color: AppColors.stepperTextColor,
                              ),
                              SizedBox(width: 3.w),
                              Text(
                                '${ad.location}  ',
                                style: AppTextStyles.descriptions.copyWith(
                                  color: AppColors.stepperTextColor,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 12.sp,
                                ),
                              ),
                              Icon(
                                Icons.chevron_right,
                                size: 14.sp,
                                color: AppColors.stepperTextColor,
                              ),
                              const Spacer(),
                              Text(
                                ad.date,
                                style: AppTextStyles.descriptions.copyWith(
                                  color: AppColors.cardLightTextColor,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 14.h),
                        ],
                      ),
                    ),
                  ),

                  // ── Sticky tab bar ─────────────────────────────────────────
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _TabBarDelegate(
                      tabBar: TabBar(
                        controller: _tabController,
                        isScrollable: true,
                        tabAlignment: TabAlignment.start,
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        labelPadding: EdgeInsets.symmetric(horizontal: 14.w),
                        indicator: UnderlineTabIndicator(
                          borderSide: BorderSide(
                            color: AppColors.stepperTextColor,
                            width: 2.5,
                          ),
                          insets: EdgeInsets.symmetric(horizontal: -4.w),
                        ),
                        labelColor: AppColors.stepperTextColor,
                        unselectedLabelColor: AppColors.cardLightTextColor,
                        labelStyle: AppTextStyles.descriptions2.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.sp,
                        ),
                        unselectedLabelStyle: AppTextStyles.descriptions
                            .copyWith(
                              fontWeight: FontWeight.w500,
                              fontSize: 13.sp,
                            ),
                        dividerColor: AppColors.borderOutlineColor,
                        dividerHeight: 1,
                        tabs: _tabs
                            .map((t) => Tab(text: t, height: 40.h))
                            .toList(),
                      ),
                    ),
                  ),

                  // ── Tab body ───────────────────────────────────────────────
                  SliverToBoxAdapter(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: _buildTabBody(
                        _tabController.index,
                        ad,
                        detailResponse,
                      ),
                    ),
                  ),

                  SliverToBoxAdapter(child: SizedBox(height: 40.h)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTabBody(
    int index,
    MyAdModel ad,
    MyAdDetailResponseModel? detailResponse,
  ) {
    switch (index) {
      case 0:
        return _AnalyticsTab(
          key: const ValueKey('analytics'),
          ad: ad,
          detailResponse: detailResponse,
        );
      case 1:
        return _OverviewTab(
          key: const ValueKey('overview'),
          ad: ad,
          detailResponse: detailResponse,
        );
      case 2:
        return _DetailsTab(
          key: const ValueKey('details'),
          ad: ad,
          detailResponse: detailResponse,
        );
      case 3:
        return _PhotosTab(
          key: const ValueKey('photos'),
          ad: ad,
          detailResponse: detailResponse,
        );
      default:
        return const SizedBox();
    }
  }

  Widget _buildRejectedTabBody(int index, MyAdModel ad) {
    switch (index) {
      case 0:
        return _RejectedOverviewTab(
          key: const ValueKey('overview_rej'),
          ad: ad,
        );
      case 1:
        return _DetailsTab(key: const ValueKey('details_rej'), ad: ad);
      case 2:
        return _PhotosTab(key: const ValueKey('photos_rej'), ad: ad);
      default:
        return const SizedBox();
    }
  }

  void _showOptionsBottomSheet(BuildContext context) {
    final bloc = context.read<MyAdDetailBloc>();
    final adId = widget.ad.id;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.whiteColor,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColors.borderDashedOutlineColor, // #D9D9D9
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              SizedBox(height: 24.h),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      Icons.arrow_back,
                      color: AppColors.titleTextColor,
                      size: 24.sp,
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Text(
                    'Options',
                    style: AppTextStyles.title.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.titleTextColor,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24.h),
              _BottomSheetOption(
                icon: Icons.edit_outlined,
                label: 'Edit Ad',
                onTap: () => Navigator.pop(context),
              ),
              _BottomSheetOption(
                icon: Icons.rocket_launch_outlined,
                label: 'Promote Ad',
                onTap: () => Navigator.pop(context),
              ),
              _BottomSheetOption(
                icon: Icons.pause,
                label: 'Pause Ad',
                onTap: () {
                  Navigator.pop(context);
                  bloc.add(PauseAdEvent(adId));
                },
              ),
              _BottomSheetOption(
                icon: Icons.play_arrow_outlined,
                label: 'Reactivate Ad',
                onTap: () {
                  Navigator.pop(context);
                  bloc.add(ReactivateAdEvent(adId));
                },
              ),
              _BottomSheetOption(
                icon: Icons.check_circle_outline,
                label: 'Mark as Sold',
                onTap: () {
                  Navigator.pop(context);
                  bloc.add(MarkAdSoldEvent(adId));
                },
              ),
              _BottomSheetOption(
                icon: Icons.delete_outline,
                label: 'Delete Ad',
                isDestructive: true,
                onTap: () {
                  Navigator.pop(context);
                  bloc.add(DeleteAdEvent(adId));
                },
              ),
              SizedBox(height: 20.h),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusBasedLayout(BuildContext context, MyAdModel ad) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, true);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bgColor, // #F8FAFC
        appBar: AppBar(
          backgroundColor: AppColors.bgColor,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: AppColors.titleTextColor),
            onPressed: () => Navigator.pop(context, true),
          ),
          actions: [
            _AppBarAction(
              icon: Icons.edit_outlined,
              color: const Color(0xFF4C6FFF),
              bg: AppColors.containercolor, // #D5E9FF
              isBgSolid: true,
              onTap: () {},
            ),
            if (ad.status == 'pending') ...[
              SizedBox(width: 8.w),
              _AppBarAction(
                icon: Icons.close,
                color: AppColors.redColor1,
                bg: AppColors.bannerColor1, // #FFDFDB
                isBgSolid: true,
                onTap: () {},
              ),
            ],
            SizedBox(width: 16.w),
          ],
        ),
        body: BlocBuilder<MyAdDetailBloc, MyAdDetailState>(
          builder: (context, state) {
            MyAdDetailResponseModel? detailResponse;
            if (state is MyAdDetailLoaded) {
              detailResponse = state.detail;
            }

            return ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              children: [
                // 1. Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: SizedBox(
                    height: 220.h,
                    child: _ImageHeader(
                      imageUrl: ad.imageUrl,
                      videoUrl: detailResponse?.data?.videoUrl,
                    ),
                  ),
                ),
                SizedBox(height: 16.h),

                // 2. Title Block
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              ad.price,
                              style: AppTextStyles.title.copyWith(
                                fontSize: 24.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.titleTextColor,
                              ),
                            ),
                          ),
                          _ConditionBadge(
                            condition:
                                detailResponse?.data?.status ?? ad.status,
                          ),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        ad.title,
                        style: AppTextStyles.title2.copyWith(
                          color: AppColors.titleTextColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 14.sp,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 14.sp,
                            color: AppColors.stepperTextColor, // #4C6FFF
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            '${ad.location}  ',
                            style: AppTextStyles.descriptions.copyWith(
                              color: AppColors.cardLightTextColor,
                              fontSize: 12.sp,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            size: 14.sp,
                            color: AppColors.stepperTextColor,
                          ),
                          const Spacer(),
                          Text(
                            ad.date,
                            style: AppTextStyles.descriptions.copyWith(
                              color: AppColors.cardLightTextColor,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12.h),

                // 3. Status Banner
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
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
                      SizedBox(width: 8.w),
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
                              SizedBox(height: 2.h),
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
                SizedBox(height: 12.h),

                // 4. Tabs
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    padding: EdgeInsets.zero,
                    labelPadding: EdgeInsets.symmetric(horizontal: 16.w),
                    indicator: UnderlineTabIndicator(
                      borderSide: BorderSide(
                        color: AppColors.stepperTextColor,
                        width: 2.5,
                      ),
                      insets: EdgeInsets.symmetric(horizontal: -4.w),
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
                      Tab(text: 'Photos', height: 44),
                    ],
                  ),
                ),
                SizedBox(height: 12.h),

                // 5. Tab Body
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: _buildRejectedTabBody(_tabController.index, ad),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RejectedOverviewTab extends StatelessWidget {
  final MyAdModel ad;
  const _RejectedOverviewTab({super.key, required this.ad});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Description Block
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Description',
                style: AppTextStyles.title2.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.sp,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Selling my personal MacBook Pro 16" with M3 Pro chip — purchased directly from Apple in December 2023. My daily driver for video editing and software development, performing flawlessly.',
                style: AppTextStyles.descriptions.copyWith(
                  color: AppColors.cardLightTextColor,
                  fontSize: 13.sp,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 8.h),
              GestureDetector(
                onTap: () {},
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Read more',
                      style: AppTextStyles.descriptions.copyWith(
                        color: AppColors.stepperTextColor,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Icon(
                      Icons.chevron_right,
                      size: 16.sp,
                      color: AppColors.stepperTextColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),

        // Seller Profile
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Row(
            children: [
              Stack(
                children: [
                  Container(
                    width: 44.w,
                    height: 44.w,
                    decoration: BoxDecoration(
                      color: AppColors.stepperTextColor, // #4C6FFF
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        'JM',
                        style: AppTextStyles.title2.copyWith(
                          color: AppColors.whiteColor,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 12.w,
                      height: 12.w,
                      decoration: BoxDecoration(
                        color: AppColors.liveColor, // #22C55E
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.whiteColor,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'James Mitchell',
                      style: AppTextStyles.title2.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.sp,
                        color: AppColors.titleTextColor,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Member since Jan 2022 · 47 listings',
                      style: AppTextStyles.descriptions.copyWith(
                        color: AppColors.cardLightTextColor,
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),

        // Safety Tips
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.shield_outlined,
                    size: 16.sp,
                    color: AppColors.titleTextColor,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    'SAFETY TIPS',
                    style: AppTextStyles.title2.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.sp,
                      letterSpacing: 0.5,
                      color: AppColors.titleTextColor,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              _SafetyTipItem(text: 'Meet in a safe, public place to inspect.'),
              _SafetyTipItem(text: 'Never go alone to meet a buyer / seller.'),
              _SafetyTipItem(text: 'Never pay without seeing the item first.'),
              _SafetyTipItem(
                text: 'Avoid wire transfers — use secure payment.',
              ),
            ],
          ),
        ),
        SizedBox(height: 40.h),
      ],
    );
  }
}

class _SafetyTipItem extends StatelessWidget {
  final String text;
  const _SafetyTipItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: AppTextStyles.descriptions.copyWith(
              color: AppColors.titleTextColor,
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.descriptions.copyWith(
                color: AppColors.titleTextColor,
                fontSize: 12.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Image header ─────────────────────────────────────────────────────────────
class _ImageHeader extends StatelessWidget {
  final String imageUrl;
  final String? videoUrl;
  const _ImageHeader({required this.imageUrl, this.videoUrl});

  @override
  Widget build(BuildContext context) {
    if (videoUrl != null && videoUrl!.isNotEmpty) {
      return _VideoPlayerWidget(videoUrl: videoUrl!);
    }

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        color: const Color(0xFFF3F4F6),
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 48,
          color: AppColors.cardLightTextColor,
        ),
      ),
    );
  }
}

// ── App bar icon action ───────────────────────────────────────────────────────
class _AppBarAction extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color? bg;
  final bool isBgSolid;
  final VoidCallback onTap;

  const _AppBarAction({
    required this.icon,
    required this.color,
    required this.onTap,
    this.bg,
    this.isBgSolid = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34.w,
        height: 34.w,
        decoration: BoxDecoration(
          color: bg != null
              ? (isBgSolid ? bg! : bg!.withValues(alpha: 0.10))
              : AppColors.whiteColor,
          shape: BoxShape.circle,
          boxShadow: bg == null
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 6,
                  ),
                ]
              : null,
        ),
        child: Icon(icon, size: 17.sp, color: color),
      ),
    );
  }
}

// ── Condition badge ───────────────────────────────────────────────────────────
class _ConditionBadge extends StatelessWidget {
  final String condition;
  const _ConditionBadge({required this.condition});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: AppColors.stepperTextColor,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        condition,
        style: AppTextStyles.cardText1.copyWith(
          color: AppColors.whiteColor,
          fontSize: 10.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ── Sticky tab bar delegate ───────────────────────────────────────────────────
class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  const _TabBarDelegate({required this.tabBar});

  double get extent => max(48.h, 48.0);

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      height: extent,
      color: AppColors.whiteColor,
      child: tabBar,
    );
  }

  @override
  double get maxExtent => extent;
  @override
  double get minExtent => extent;
  @override
  bool shouldRebuild(covariant _TabBarDelegate oldDelegate) => false;
}

// ════════════════════════════════════════════════════════════════════════════
// ── ANALYTICS TAB ────────────────────────────────────────────────────────────
// ════════════════════════════════════════════════════════════════════════════
class _AnalyticsTab extends StatelessWidget {
  final MyAdModel ad;
  final MyAdDetailResponseModel? detailResponse;
  const _AnalyticsTab({super.key, required this.ad, this.detailResponse});

  @override
  Widget build(BuildContext context) {
    List<_StatData> displayStats = _analyticsStats;

    if (detailResponse?.analytics != null) {
      final a = detailResponse!.analytics!;
      displayStats = [
        _StatData(
          icon: Icons.remove_red_eye_outlined,
          iconColor: const Color(0xFF4C6FFF),
          value: a.clickCount.toString(),
          label: 'Total Views',
          change: '-',
          isPositive: true,
        ),
        _StatData(
          icon: Icons.ads_click_outlined,
          iconColor: const Color(0xFF00B8D9),
          value: a.clickCount.toString(),
          label: 'Total Clicks',
          change: '-',
          isPositive: true,
        ),
        _StatData(
          icon: Icons.favorite_outline,
          iconColor: const Color(0xFFFF3B30),
          value: a.shareCount.toString(),
          label: 'Total Shares',
          change: '-',
          isPositive: true,
        ),
        _StatData(
          icon: Icons.chat_bubble_outline,
          iconColor: const Color(0xFF34C98A),
          value: a.chatCount.toString(),
          label: 'Total Chats',
          change: '-',
          isPositive: true,
        ),
        _StatData(
          icon: Icons.send_outlined,
          iconColor: const Color(0xFF8B5CF6),
          value: a.totalLeads.toString(),
          label: 'Total Leads',
          change: '-',
          isPositive: true,
        ),
        _StatData(
          icon: Icons.bar_chart_outlined,
          iconColor: const Color(0xFFFF9500),
          value: a.conversionRate,
          label: 'Conv. Rate',
          change: '-',
          isPositive: true,
        ),
      ];
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── 3-col stats grid ────────────────────────────────────────
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: displayStats.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10.h,
              crossAxisSpacing: 10.w,
              childAspectRatio: 1.10,
            ),
            itemBuilder: (_, i) => _AnalyticCard(data: displayStats[i]),
          ),

          SizedBox(height: 24.h),

          // ── View this week ──────────────────────────────────────────
          Text(
            'View this week',
            style: AppTextStyles.title2.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.titleTextColor,
            ),
          ),
          SizedBox(height: 16.h),
          SizedBox(
            height: 160.h,
            child: _WeeklyChart(data: _weeklyData, labels: _weekDays),
          ),
        ],
      ),
    );
  }
}

// ── Analytics stat card ───────────────────────────────────────────────────────
class _AnalyticCard extends StatelessWidget {
  final _StatData data;
  const _AnalyticCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final changeColor = data.isPositive
        ? AppColors.activeStatusColor
        : AppColors.redColor1;
    final changeBg = data.isPositive
        ? AppColors.reactoveColor
        : AppColors.bannerColor1;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.titleTextColor.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(10.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(5.w),
                decoration: BoxDecoration(
                  color: AppColors.containercolor, // #D5E9FF
                  borderRadius: BorderRadius.circular(7.r),
                ),
                child: Icon(
                  data.icon,
                  size: 14.sp,
                  color: AppColors.stepperTextColor,
                ), // #4C6FFF
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: changeBg,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  data.change,
                  style: AppTextStyles.cardText.copyWith(
                    color: data.change == '-'
                        ? AppColors.stepperTextColor
                        : changeColor,
                    fontSize: 9.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            data.value,
            style: AppTextStyles.title2.copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.titleTextColor,
            ),
          ),
          Text(
            data.label,
            style: AppTextStyles.cardText.copyWith(
              color: AppColors.cardLightTextColor,
              fontSize: 10.sp,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Weekly line chart (custom painter) ───────────────────────────────────────
class _WeeklyChart extends StatelessWidget {
  final List<double> data;
  final List<String> labels;
  const _WeeklyChart({required this.data, required this.labels});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _LinePainter(data: data, labels: labels),
      child: const SizedBox.expand(),
    );
  }
}

class _LinePainter extends CustomPainter {
  final List<double> data;
  final List<String> labels;

  _LinePainter({required this.data, required this.labels});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    const double labelHeight = 20;
    const double topPadding = 30;
    final chartHeight = size.height - labelHeight - topPadding;
    final chartWidth = size.width;
    final maxVal = data.reduce(max);

    final stepX = chartWidth / (data.length - 1);

    // Convert data to points
    List<Offset> points = [];
    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      final y = topPadding + chartHeight * (1 - data[i] / maxVal);
      points.add(Offset(x, y));
    }

    // ── Gradient fill ────────────────────────────────────────────────
    final path = Path();
    path.moveTo(points.first.dx, size.height - labelHeight);
    for (final pt in points) {
      path.lineTo(pt.dx, pt.dy);
    }
    path.lineTo(points.last.dx, size.height - labelHeight);
    path.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF4C6FFF).withValues(alpha: 0.15),
          const Color(0xFF4C6FFF).withValues(alpha: 0.00),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(path, fillPaint);

    // ── Line ─────────────────────────────────────────────────────────
    final linePaint = Paint()
      ..color = const Color(0xFF4C6FFF)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final linePath = Path();
    linePath.moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final curr = points[i];
      final cpX = (prev.dx + curr.dx) / 2;
      linePath.cubicTo(cpX, prev.dy, cpX, curr.dy, curr.dx, curr.dy);
    }
    canvas.drawPath(linePath, linePaint);

    // ── Tooltip on max point ──────────────────────────────────────────
    final maxIndex = data.indexOf(maxVal);
    final maxPt = points[maxIndex];

    // Dot
    canvas.drawCircle(maxPt, 5, Paint()..color = const Color(0xFF4C6FFF));
    canvas.drawCircle(
      maxPt,
      8,
      Paint()
        ..color = const Color(0xFF4C6FFF).withValues(alpha: 0.20)
        ..style = PaintingStyle.fill,
    );

    // Tooltip bubble
    const tooltipText = '500';
    final tpStyle = TextStyle(
      color: const Color(0xFF4C6FFF),
      fontSize: 11,
      fontWeight: FontWeight.w700,
      fontFamily: 'PlusJakartaSans',
    );
    final tpPainter = TextPainter(
      text: TextSpan(text: tooltipText, style: tpStyle),
      textDirection: TextDirection.ltr,
    )..layout();

    final tpW = tpPainter.width + 16;
    final tpH = tpPainter.height + 8;
    final tpLeft = (maxPt.dx - tpW / 2).clamp(0.0, size.width - tpW);
    final tpTop = maxPt.dy - tpH - 10;

    final tpBgColor = const Color(0xFF4C6FFF).withValues(alpha: 0.15);

    final tpRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(tpLeft.toDouble(), tpTop, tpW, tpH),
      const Radius.circular(6),
    );

    // Bubble body
    canvas.drawRRect(tpRect, Paint()..color = tpBgColor);

    // Arrow pointing down
    final arrowPath = Path();
    arrowPath.moveTo(maxPt.dx - 5, tpTop + tpH);
    arrowPath.lineTo(maxPt.dx + 5, tpTop + tpH);
    arrowPath.lineTo(maxPt.dx, tpTop + tpH + 5);
    arrowPath.close();
    canvas.drawPath(arrowPath, Paint()..color = tpBgColor);

    tpPainter.paint(canvas, Offset(tpLeft + 8, tpTop + 4));

    // ── X-axis labels ─────────────────────────────────────────────────
    final labelStyle = TextStyle(
      color: const Color(0xFF8B8E97),
      fontSize: 10,
      fontFamily: 'PlusJakartaSans',
    );
    for (int i = 0; i < labels.length; i++) {
      final lp = TextPainter(
        text: TextSpan(text: labels[i], style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      lp.paint(
        canvas,
        Offset(points[i].dx - lp.width / 2, size.height - labelHeight + 4),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ════════════════════════════════════════════════════════════════════════════
// ── OVERVIEW TAB ─────────────────────────────────────────────────────────────
// ════════════════════════════════════════════════════════════════════════════
class _OverviewTab extends StatelessWidget {
  final MyAdModel ad;
  final MyAdDetailResponseModel? detailResponse;
  const _OverviewTab({super.key, required this.ad, this.detailResponse});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ad Overview',
            style: AppTextStyles.title2.copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 16.h),
          _InfoRow(label: 'Ad Number', value: ad.adNumber),
          _InfoRow(label: 'Category', value: ad.category),
          _InfoRow(label: 'Location', value: ad.location),
          _InfoRow(label: 'Date Posted', value: ad.date),
          _InfoRow(
            label: 'Status',
            value: (detailResponse?.data?.status ?? ad.status).toUpperCase(),
          ),
          if (ad.badge != null)
            _InfoRow(label: 'Badge', value: ad.badge!.toUpperCase()),
          SizedBox(height: 20.h),
          Text(
            'Description',
            style: AppTextStyles.title2.copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 8.h),
          Text(
            'This ad was posted to help sell the item quickly at a competitive price. '
            'The item is in great condition and ready for immediate purchase. '
            'Contact us for more details or to arrange a viewing.',
            style: AppTextStyles.descriptions.copyWith(
              color: AppColors.subtitleTextColor,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Text(
            label,
            style: AppTextStyles.descriptions.copyWith(
              color: AppColors.cardLightTextColor,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: AppTextStyles.descriptions2.copyWith(
              color: AppColors.titleTextColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// ── DETAILS TAB ──────────────────────────────────────────────────────────────
// ════════════════════════════════════════════════════════════════════════════
class _DetailsTab extends StatelessWidget {
  final MyAdModel ad;
  final MyAdDetailResponseModel? detailResponse;
  const _DetailsTab({super.key, required this.ad, this.detailResponse});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Listing Details',
            style: AppTextStyles.title2.copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 16.h),
          _DetailChip(label: 'Condition', value: 'Used'),
          SizedBox(height: 10.h),
          _DetailChip(label: 'Price', value: ad.price),
          SizedBox(height: 10.h),
          _DetailChip(label: 'Category', value: ad.category),
          SizedBox(height: 10.h),
          _DetailChip(label: 'Ad Number', value: ad.adNumber),
          SizedBox(height: 10.h),
          _DetailChip(label: 'Location', value: ad.location),
          SizedBox(height: 24.h),
          Text(
            'Seller Actions',
            style: AppTextStyles.title2.copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 14.h),
          Row(
            children: [
              Expanded(
                child: _DetailActionButton(
                  icon: Icons.edit_outlined,
                  label: 'Edit Ad',
                  color: AppColors.stepperTextColor,
                  isOutlined: true,
                  onTap: () {},
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _DetailActionButton(
                  icon: Icons.rocket_launch_outlined,
                  label: 'Promote',
                  color: AppColors.stepperTextColor,
                  isOutlined: false,
                  onTap: () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  final String label;
  final String value;
  const _DetailChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.borderOutlineColor),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: AppTextStyles.descriptions.copyWith(
              color: AppColors.cardLightTextColor,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: AppTextStyles.descriptions2.copyWith(
              color: AppColors.titleTextColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isOutlined;
  final VoidCallback onTap;
  const _DetailActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.isOutlined,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44.h,
        decoration: BoxDecoration(
          color: isOutlined
              ? AppColors.whiteColor
              : color.withValues(alpha: 0.10),
          border: isOutlined
              ? Border.all(color: AppColors.TextFieldHintColor)
              : null,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16.sp, color: color),
            SizedBox(width: 6.w),
            Text(
              label,
              style: AppTextStyles.descriptions2.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// ── PHOTOS TAB ───────────────────────────────────────────────────────────────
// ════════════════════════════════════════════════════════════════════════════
class _PhotosTab extends StatelessWidget {
  final MyAdModel ad;
  final MyAdDetailResponseModel? detailResponse;
  const _PhotosTab({super.key, required this.ad, this.detailResponse});

  // Extra sample images for the grid
  static const List<String> _sampleImages = [
    'https://images.unsplash.com/photo-1621007947382-bb3c3994e3fb?w=400&q=80',
    'https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=400&q=80',
    'https://images.unsplash.com/photo-1592750475338-74b7b21085ab?w=400&q=80',
    'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=400&q=80',
    'https://images.unsplash.com/photo-1606152421802-db97b9c7a11b?w=400&q=80',
    'https://images.unsplash.com/photo-1610945265064-0e34e5519bbf?w=400&q=80',
  ];

  @override
  Widget build(BuildContext context) {
    List<String> images = _sampleImages;
    String? videoUrl;
    if (detailResponse?.data != null) {
      if (detailResponse!.data!.extractedImages.isNotEmpty) {
        images = detailResponse!.data!.extractedImages;
      }
      videoUrl = detailResponse!.data!.videoUrl;
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Photos',
                style: AppTextStyles.title2.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: AppColors.stepperTextColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  '${images.length}',
                  style: AppTextStyles.cardText.copyWith(
                    color: AppColors.stepperTextColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: images.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8.w,
              mainAxisSpacing: 8.h,
              childAspectRatio: 1.0,
            ),
            itemBuilder: (_, i) => ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: Image.network(
                images[i],
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: AppColors.borderOutlineColor,
                  child: Icon(
                    Icons.image_outlined,
                    color: AppColors.cardLightTextColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;
  const _VideoPlayerWidget({required this.videoUrl});

  @override
  State<_VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<_VideoPlayerWidget> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
      ..initialize().then((_) {
        setState(() {
          _isInitialized = true;
        });
      });

    _controller.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    if (duration.inHours > 0) {
      return '${duration.inHours}:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Container(
        height: 200.h,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.bgColor,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    final position = _controller.value.position;
    final duration = _controller.value.duration;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: Stack(
        alignment: Alignment.center,
        children: [
          AspectRatio(
            aspectRatio: _controller.value.aspectRatio,
            child: VideoPlayer(_controller),
          ),
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                _controller.value.isPlaying
                    ? _controller.pause()
                    : _controller.play();
              },
              child: Container(
                color: Colors.black.withValues(
                  alpha: _controller.value.isPlaying ? 0.0 : 0.3,
                ),
              ),
            ),
          ),
          // Gradient at the bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Container(
                height: 80.h,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.70),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (!_controller.value.isPlaying)
            IgnorePointer(
              child: Container(
                width: 52.w,
                height: 52.w,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 30.sp,
                ),
              ),
            ),
          Positioned(
            bottom: 10.h,
            left: 14.w,
            right: 14.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 16.h,
                  child: VideoProgressIndicator(
                    _controller,
                    allowScrubbing: true,
                    padding: EdgeInsets.symmetric(vertical: 6.h),
                    colors: VideoProgressColors(
                      playedColor: AppColors.stepperTextColor,
                      bufferedColor: Colors.grey.withValues(alpha: 0.5),
                      backgroundColor: Colors.white.withValues(alpha: 0.4),
                    ),
                  ),
                ),
                SizedBox(height: 2.h),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        _controller.value.isPlaying
                            ? _controller.pause()
                            : _controller.play();
                      },
                      child: Icon(
                        _controller.value.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 16.sp,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    GestureDetector(
                      onTap: () {
                        _controller.setVolume(
                          _controller.value.volume > 0 ? 0 : 1,
                        );
                      },
                      child: Icon(
                        _controller.value.volume > 0
                            ? Icons.volume_up_rounded
                            : Icons.volume_off_rounded,
                        color: Colors.white,
                        size: 16.sp,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      '${_formatDuration(position)} / ${_formatDuration(duration)}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'PlusJakartaSans',
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.fullscreen_rounded,
                      color: Colors.white,
                      size: 16.sp,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomSheetOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  const _BottomSheetOption({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20.sp,
              color: isDestructive
                  ? AppColors.redColor1
                  : AppColors.titleTextColor,
            ),
            SizedBox(width: 16.w),
            Text(
              label,
              style: AppTextStyles.title2.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: isDestructive
                    ? AppColors.redColor1
                    : AppColors.titleTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
