import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/home/presentation/widgets/home_top_bar.dart';
import 'package:cell_it/features/home/presentation/widgets/tablet_navigation_bar.dart';
import 'package:cell_it/features/navigation/presentation/pages/main_navigation_screen.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_state.dart';
import 'package:cell_it/features/profile/presentation/screens/all_listings_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/profile_screen.dart';
import 'package:cell_it/features/profile/presentation/widgets/public_profile_widgets.dart';
import 'package:cell_it/features/search/presentation/pages/search_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cell_it/l10n/app_localizations.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/features/chat/presentation/bloc/create_room_bloc/create_room_bloc.dart';
import 'package:cell_it/features/chat/presentation/bloc/create_room_bloc/create_room_event.dart';
import 'package:cell_it/features/chat/presentation/bloc/create_room_bloc/create_room_state.dart';
import 'package:cell_it/features/chat/presentation/pages/conversation_screen.dart';

class PublicProfileScreen extends StatefulWidget {
  const PublicProfileScreen({super.key});

  @override
  State<PublicProfileScreen> createState() => _PublicProfileScreenState();
}

class _PublicProfileScreenState extends State<PublicProfileScreen> {
  final LayerLink _optionsLayerLink = LayerLink();
  OverlayEntry? _optionsOverlay;

  @override
  void dispose() {
    _removeOptionsOverlay();
    super.dispose();
  }

  void _removeOptionsOverlay() {
    _optionsOverlay?.remove();
    _optionsOverlay = null;
  }

  void _toggleOptionsOverlay(BuildContext context, String? userId) {
    if (_optionsOverlay != null) {
      _removeOptionsOverlay();
      return;
    }

    final overlay = Overlay.of(context);

    _optionsOverlay = OverlayEntry(
      builder: (overlayContext) => Stack(
        children: [
          // Dismiss on outside tap
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _removeOptionsOverlay,
              child: const SizedBox.expand(),
            ),
          ),
          // Floating menu card anchored below 3-dots button
          Positioned(
            child: CompositedTransformFollower(
              link: _optionsLayerLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.bottomRight,
              followerAnchor: Alignment.topRight,
              offset: Offset(0, 10.sp),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  width: 200.sp,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.sp,
                    vertical: 14.sp,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.10),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                    border: Border.all(
                      color: const Color(0xFFF1F5F9),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Report User
                      InkWell(
                        onTap: () {
                          _removeOptionsOverlay();
                          showDialog(
                            context: context,
                            builder: (context) => ReportUserCustomDialog(
                              userId: userId ?? '',
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(8.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 4.sp),
                          child: Row(
                            children: [
                              Container(
                                width: 34.sp,
                                height: 34.sp,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF8FAFC),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.error_outline_rounded,
                                  size: 18.sp,
                                  color: const Color(0xFF1E293B),
                                ),
                              ),
                              SizedBox(width: 12.sp),
                              Text(
                                'Report User',
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1E293B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 10.sp),
                      // Block User
                      InkWell(
                        onTap: () {
                          _removeOptionsOverlay();
                          showDialog(
                            context: context,
                            builder: (context) => BlockUserCustomDialog(
                              onYes: () {
                                Navigator.pop(context);
                              },
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(8.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 4.sp),
                          child: Row(
                            children: [
                              Container(
                                width: 34.sp,
                                height: 34.sp,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF8FAFC),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.block_flipped,
                                  size: 18.sp,
                                  color: const Color(0xFF1E293B),
                                ),
                              ),
                              SizedBox(width: 12.sp),
                              Text(
                                'Block User',
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1E293B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    overlay.insert(_optionsOverlay!);
  }

  void _handleShare(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.read<PublicProfileBloc>().state;
    final origin = _getSafeOrigin(context);
    if (state is PublicProfileLoaded) {
      final profile = state.profileData.profile;
      final name = profile?.name ?? l10n.unknownUser;
      final url = 'cellit://user/${profile?.id ?? ''}';
      SharePlus.instance.share(
        ShareParams(
          text: '${l10n.shareProfilePrefix}$name${l10n.shareProfileSuffix}$url',
          sharePositionOrigin: origin,
        ),
      );
    } else {
      SharePlus.instance.share(
        ShareParams(
          text: l10n.shareProfileFallback,
          sharePositionOrigin: origin,
        ),
      );
    }
  }

  Rect _getSafeOrigin(BuildContext context) {
    try {
      final box = context.findRenderObject() as RenderBox?;
      if (box != null &&
          box.hasSize &&
          box.size.width > 0 &&
          box.size.height > 0) {
        final origin = box.localToGlobal(Offset.zero) & box.size;
        if (origin.width > 0 && origin.height > 0) {
          return origin;
        }
      }
    } catch (_) {}
    final size = MediaQuery.of(context).size;
    return Rect.fromLTWH(
      size.width / 4,
      size.height / 4,
      size.width / 2,
      size.height / 2,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CreateRoomBloc, CreateRoomState>(
      listener: (context, state) {
        if (state is CreateRoomSuccess) {
          final publicState = context.read<PublicProfileBloc>().state;
          String sellerName = 'Seller';
          String? otherUserId;
          if (publicState is PublicProfileLoaded) {
            sellerName = publicState.profileData.profile?.name ?? 'Seller';
            otherUserId = publicState.profileData.profile?.id;
          }
          Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(
              builder: (_) => ConversationScreen(
                adId: state.adId,
                sellerName: sellerName,
                roomId: state.roomId,
                otherUserId: otherUserId,
              ),
            ),
          );
        } else if (state is CreateRoomFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: Responsive.isTablet(context)
          ? _buildTabletLayout(context)
          : _buildMobileLayout(context),
    );
  }

  // ---------------------------------------------------------------------------
  // Tablet Layout
  // ---------------------------------------------------------------------------
  Widget _buildTabletLayout(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: HomeTopBar(
        onAvatarTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProfileScreen()),
          );
        },
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 12.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomSearchTextField(
                imagePath: AppImages.searchIcon,
                searchController: TextEditingController(),
                hintText: 'Search for products',
                readOnly: true,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SearchScreen()),
                  );
                },
              ),
              SizedBox(height: 16.sp),
              TabletNavigationBar(
                onHomeTap: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (_) =>
                          const MainNavigationScreen(initialIndex: 0),
                    ),
                    (route) => false,
                  );
                },
                onChatTap: () {
                  AuthGate.check(context, () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (_) =>
                            const MainNavigationScreen(initialIndex: 1),
                      ),
                      (route) => false,
                    );
                  });
                },
                onMyAdsTap: () {
                  AuthGate.check(context, () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (_) =>
                            const MainNavigationScreen(initialIndex: 3),
                      ),
                      (route) => false,
                    );
                  });
                },
                onSellTap: () {
                  AuthGate.check(context, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CreateListingScreen(),
                      ),
                    );
                  });
                },
              ),
              SizedBox(height: 16.sp),
              // Top Action Row (Back button & Share / Options)
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: EdgeInsets.all(4.sp),
                      child: Image.asset(
                        AppImages.arrowleft,
                        width: 24.sp,
                        height: 24.sp,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Black Share Button
                  InkWell(
                    onTap: () => _handleShare(context),
                    child: Container(
                      width: 36.sp,
                      height: 36.sp,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1E293B),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Image.asset(
                        AppImages.share,
                        height: 14.sp,
                        width: 14.sp,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(width: 10.sp),
                  // Grey More Options Button (with anchored floating popup menu)
                  CompositedTransformTarget(
                    link: _optionsLayerLink,
                    child: InkWell(
                      onTap: () {
                        final state = context.read<PublicProfileBloc>().state;
                        String? userId;
                        if (state is PublicProfileLoaded) {
                          userId = state.profileData.profile?.id;
                        }
                        _toggleOptionsOverlay(context, userId);
                      },
                      child: Container(
                        width: 36.sp,
                        height: 36.sp,
                        decoration: const BoxDecoration(
                          color: Color(0xFF94A3B8),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.more_vert,
                          color: Colors.white,
                          size: 20.sp,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.sp),
              BlocBuilder<PublicProfileBloc, PublicProfileState>(
                builder: (context, state) {
                  if (state is PublicProfileLoading) {
                    return const ProfileSkeleton();
                  } else if (state is PublicProfileError) {
                    return Center(child: Text(state.message));
                  } else if (state is PublicProfileLoaded) {
                    final data = state.profileData;
                    final profile = data.profile;
                    final performance = data.performance;
                    final listings = data.publishedListings?.data ?? [];
                    final soldAds = data.soldAds?.data ?? [];

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 2-Column Section
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left Column: About & Performance
                            Expanded(
                              flex: 1,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AboutCard(
                                    about: (profile?.about != null &&
                                            profile!.about!.isNotEmpty)
                                        ? profile.about!
                                        : 'Selling my personal MacBook Pro 16" with M3 Pro chip — purchased directly from Apple in December 2023. My daily driver for video editing and software development, performing flawlessly.',
                                  ),
                                  SizedBox(height: 16.sp),
                                  if (performance != null)
                                    PerformanceCard(performance: performance),
                                ],
                              ),
                            ),
                            SizedBox(width: 24.sp),
                            // Right Column: Avatar, UserInfoCard & Action Buttons
                            Expanded(
                              flex: 1,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Avatar
                                  CircleAvatar(
                                    radius: 46.r,
                                    backgroundColor: AppColors.ScrollColor,
                                    backgroundImage: profile?.profileImage !=
                                                null &&
                                            profile!.profileImage!.isNotEmpty
                                        ? CachedNetworkImageProvider(
                                            ApiUrl.resolveUrl(
                                              profile.profileImage!,
                                            ),
                                          )
                                        : const AssetImage(AppImages.Avatar)
                                            as ImageProvider,
                                  ),
                                  SizedBox(height: 16.sp),
                                  UserInfoCard(profile: profile),
                                  SizedBox(height: 16.sp),
                                  _PublicProfileUserActionButtons(
                                    phone: profile?.phone,
                                    userId: profile?.id,
                                    sellerName: profile?.name,
                                    adId: listings.isNotEmpty
                                        ? listings.first.id
                                        : (soldAds.isNotEmpty
                                            ? soldAds.first.id
                                            : null),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 28.sp),
                        // Published Listing
                        SectionHeader(
                          title: l10n.publishedListings,
                          countLabel: l10n.seeAllCount(
                            data.publishedListings?.count ?? 0,
                          ),
                          onSeeAll: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AllListingsScreen(
                                  title: l10n.publishedListings,
                                  initialListings: listings,
                                  address: profile?.address ?? '',
                                  userId: profile?.id ?? '',
                                  listType: 'published',
                                  totalPages:
                                      data.publishedListings?.totalPages ?? 1,
                                ),
                              ),
                            );
                          },
                        ),
                        SizedBox(height: 16.sp),
                        ListingsGrid(
                          items: listings,
                          tag: 'NEW',
                          address: profile?.address ?? '',
                          emptyText: l10n.noPublishedListings,
                          crossAxisCount: 3,
                        ),
                        SizedBox(height: 28.sp),
                        // Sold Ads
                        SectionHeader(
                          title: l10n.soldAdsTitle,
                          countLabel: l10n.seeAllCount(
                            data.soldAds?.count ?? 0,
                          ),
                          onSeeAll: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AllListingsScreen(
                                  title: l10n.soldAdsTitle,
                                  initialListings: soldAds,
                                  address: profile?.address ?? '',
                                  userId: profile?.id ?? '',
                                  listType: 'sold',
                                  totalPages: data.soldAds?.totalPages ?? 1,
                                ),
                              ),
                            );
                          },
                        ),
                        SizedBox(height: 16.sp),
                        ListingsGrid(
                          items: soldAds,
                          tag: 'USED',
                          address: profile?.address ?? '',
                          emptyText: l10n.noSoldAds,
                          crossAxisCount: 3,
                        ),
                        SizedBox(height: 28.sp),
                        // Safety Tips
                        const SafetyTipsCard(),
                        SizedBox(height: 24.sp),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Mobile Layout
  // ---------------------------------------------------------------------------
  Widget _buildMobileLayout(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        backgroundColor: AppColors.whiteColor,
        elevation: 0,
        leadingWidth: 70.w,
        leading: Padding(
          padding: EdgeInsets.only(left: 15.sp),
          child: IconButton(
            icon: Image.asset(
              AppImages.arrowleft,
              width: isLandscape ? 24 : 24.sp,
              height: isLandscape ? 24 : 24.sp,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Text(
          l10n.publicProfileTitle,
          style: AppTextStyles.profileTitle.copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.blackTextColor,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16.sp),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: () {
                    final state = context.read<PublicProfileBloc>().state;
                    if (state is PublicProfileLoaded) {
                      final profile = state.profileData.profile;
                      final name = profile?.name ?? l10n.unknownUser;
                      final url = 'https://cell-it-7ba63.web.app/user/${profile?.id ?? ''}';
                      SharePlus.instance.share(
                        ShareParams(
                          text:
                              '${l10n.shareProfilePrefix}$name${l10n.shareProfileSuffix}$url',
                        ),
                      );
                    } else {
                      SharePlus.instance.share(
                        ShareParams(text: l10n.shareProfileFallback),
                      );
                    }
                  },
                  child: Container(
                    width: isLandscape ? 32 : 34.sp,
                    height: isLandscape ? 32 : 34.sp,
                    decoration: const BoxDecoration(
                      color: AppColors.containerColor,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Image.asset(
                      AppImages.share,
                      height: isLandscape ? 13 : 13.sp,
                      width: isLandscape ? 13 : 13.sp,
                    ),
                  ),
                ),
                SizedBox(width: 10.sp),
                CompositedTransformTarget(
                  link: _optionsLayerLink,
                  child: InkWell(
                    onTap: () {
                      final state = context.read<PublicProfileBloc>().state;
                      String? userId;
                      if (state is PublicProfileLoaded) {
                        userId = state.profileData.profile?.id;
                      }
                      if (Responsive.isTablet(context)) {
                        _toggleOptionsOverlay(context, userId);
                        return;
                      }
                      AppBottomSheet.show(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => ProfileOptionsBottomSheet(
                          userId: userId ?? '',
                        ),
                      );
                    },
                    child: Container(
                      width: isLandscape ? 32 : 32.sp,
                      height: isLandscape ? 32 : 32.sp,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.28),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.22),
                          width: 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.more_vert,
                        color: AppColors.whiteColor,
                        size: isLandscape ? 18 : 18.sp,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<PublicProfileBloc, PublicProfileState>(
          builder: (context, state) {
            if (state is PublicProfileLoading) {
              return const ProfileSkeleton();
            } else if (state is PublicProfileError) {
              return Center(child: Text(state.message));
            } else if (state is PublicProfileLoaded) {
              final data = state.profileData;
              final profile = data.profile;
              final performance = data.performance;
              final listings = data.publishedListings?.data ?? [];
              final soldAds = data.soldAds?.data ?? [];

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.sp,
                  vertical: 14.sp,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Avatar
                    Container(
                      margin: EdgeInsets.only(bottom: 16.sp),
                      child: CircleAvatar(
                        radius: 40.r,
                        backgroundColor: AppColors.ScrollColor,
                        backgroundImage:
                            profile?.profileImage != null &&
                                profile!.profileImage!.isNotEmpty
                            ? CachedNetworkImageProvider(
                                ApiUrl.resolveUrl(profile.profileImage!),
                              )
                            : const AssetImage(AppImages.Avatar)
                                as ImageProvider,
                      ),
                    ),

                    // User Info Card
                    UserInfoCard(profile: profile),
                    SizedBox(height: 10.sp),

                    // Performance Card
                    if (performance != null) ...[
                      PerformanceCard(performance: performance),
                      SizedBox(height: 16.sp),
                    ],

                    // About Card
                    if (profile?.about != null &&
                        profile!.about!.isNotEmpty) ...[
                      AboutCard(about: profile.about!),
                      SizedBox(height: 24.sp),
                    ],

                    // Published Listing Header
                    SectionHeader(
                      title: l10n.publishedListings,
                      countLabel: l10n.seeAllCount(
                        data.publishedListings?.count ?? 0,
                      ),
                      onSeeAll: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AllListingsScreen(
                              title: l10n.publishedListings,
                              initialListings: listings,
                              address: profile?.address ?? '',
                              userId: profile?.id ?? '',
                              listType: 'published',
                              totalPages: data.publishedListings?.totalPages ?? 1,
                            ),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 16.sp),

                    // Published Listing Grid
                    ListingsGrid(
                      items: listings,
                      tag: 'NEW',
                      address: profile?.address ?? '',
                      emptyText: l10n.noPublishedListings,
                    ),
                    SizedBox(height: 24.sp),

                    // Sold Ads Header
                    SectionHeader(
                      title: l10n.soldAdsTitle,
                      countLabel: l10n.seeAllCount(data.soldAds?.count ?? 0),
                      onSeeAll: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AllListingsScreen(
                              title: l10n.soldAdsTitle,
                              initialListings: soldAds,
                              address: profile?.address ?? '',
                              userId: profile?.id ?? '',
                              listType: 'sold',
                              totalPages: data.soldAds?.totalPages ?? 1,
                            ),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 16.sp),

                    // Sold Ads Grid
                    ListingsGrid(
                      items: soldAds,
                      tag: 'SOLD',
                      address: profile?.address ?? '',
                      emptyText: l10n.noSoldAds,
                    ),
                    SizedBox(height: 24.sp),

                    // Safety Tips
                    const SafetyTipsCard(),
                    SizedBox(height: 24.sp),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// User Action Buttons (Show phone number & Chat)
// -----------------------------------------------------------------------------
class _PublicProfileUserActionButtons extends StatefulWidget {
  final String? phone;
  final String? userId;
  final String? sellerName;
  final String? adId;

  const _PublicProfileUserActionButtons({
    this.phone,
    this.userId,
    this.sellerName,
    this.adId,
  });

  @override
  State<_PublicProfileUserActionButtons> createState() =>
      _PublicProfileUserActionButtonsState();
}

class _PublicProfileUserActionButtonsState
    extends State<_PublicProfileUserActionButtons> {
  bool _showPhone = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 25.sp),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 48.sp,
            child: ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _showPhone = !_showPhone;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
                elevation: 0,
              ),
              icon: Image.asset(
                AppImages.phone,
                width: 16.sp,
                height: 16.sp,
                color: Colors.white,
              ),
              label: Text(
                _showPhone
                    ? (widget.phone?.isNotEmpty == true
                        ? widget.phone!
                        : '+92 (000) 000-0000')
                    : 'Show phone number',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(height: 12.sp),
          BlocBuilder<CreateRoomBloc, CreateRoomState>(
            builder: (context, createRoomState) {
              final isChatLoading = createRoomState is CreateRoomLoading;
              return SizedBox(
                width: double.infinity,
                height: 48.sp,
                child: ElevatedButton.icon(
                  onPressed: isChatLoading
                      ? null
                      : () {
                          AuthGate.check(context, () {
                            if (widget.adId != null &&
                                widget.adId!.isNotEmpty) {
                              context.read<CreateRoomBloc>().add(
                                    CreateRoomRequested(adId: widget.adId!),
                                  );
                            } else {
                              Navigator.of(context, rootNavigator: true).push(
                                MaterialPageRoute(
                                  builder: (_) => ConversationScreen(
                                    adId: '',
                                    sellerName: widget.sellerName ?? 'Seller',
                                    otherUserId: widget.userId,
                                  ),
                                ),
                              );
                            }
                          });
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    elevation: 0,
                  ),
                  icon: isChatLoading
                      ? SizedBox(
                          width: 16.sp,
                          height: 16.sp,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Image.asset(
                          AppImages.chats,
                          width: 16.sp,
                          height: 16.sp,
                          color: Colors.white,
                        ),
                  label: Text(
                    'Chat',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

