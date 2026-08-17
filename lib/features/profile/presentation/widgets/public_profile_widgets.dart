import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/services/location_service.dart';
import 'package:cell_it/core/widgets/dialogs/action_confirmation_dialog.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/core/widgets/universal_product_card.dart';
import 'package:cell_it/features/ad_details/presentation/pages/ad_details_screen.dart';
import 'package:cell_it/features/profile/data/models/public_profile_model.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_message_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/l10n/app_localizations.dart';
import 'package:cell_it/core/utils/price_formatter.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/utils/date_formatter.dart';

// -- User Info Card -------------------------------------------------------------

class UserInfoCard extends StatelessWidget {
  final PublicProfileInfo? profile;

  const UserInfoCard({super.key, this.profile});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderOutlineColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                profile?.name ?? l10n.unknownUser,
                style: AppTextStyles.profileTitle.copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.blackTextColor,
                ),
              ),
              SizedBox(width: 5.w),
              Image.asset(AppImages.verified, height: 15.h, width: 15.w),
            ],
          ),
          SizedBox(height: 5.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Image.asset(
                      AppImages.locationIcon,
                      height: 15.h,
                      width: 15.w,
                    ),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: profile?.address != null &&
                              profile!.address!.isNotEmpty
                          ? Text(
                              profile!.address!,
                              style: AppTextStyles.cardText3,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            )
                          : FutureBuilder<String>(
                              future: LocationService.getCurrentLocation(),
                              builder: (context, snapshot) {
                                return Text(
                                  snapshot.data?.isNotEmpty == true
                                      ? snapshot.data!
                                      : l10n.noLocation,
                                  style: AppTextStyles.cardText3,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                profile?.createdAt != null
                    ? l10n.memberSince(profile!.createdAt!.substring(0, 4))
                    : '',
                style: AppTextStyles.cardText3,
              ),
            ],
          ),
          SizedBox(height: 5.h),
          Row(
            children: [
              Container(
                width: 6.w,
                height: 6.w,
                decoration: const BoxDecoration(
                  color: AppColors.greenCheckColor,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 5.w),
              Text(
                l10n.activeNow,
                style: AppTextStyles.descriptions2.copyWith(
                  fontSize: 10.sp,
                  color: AppColors.greenCheckColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// -- Performance Card -----------------------------------------------------------

class PerformanceCard extends StatelessWidget {
  final Performance performance;

  const PerformanceCard({super.key, required this.performance});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
        //  border: Border.all(color: AppColors.borderOutlineColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.performance,
            style: AppTextStyles.profileTitle.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.limitColor,
            ),
          ),
          SizedBox(height: 8.h),
          _buildPerformanceItem(
            imagPath: AppImages.increaseLimit,
            iconColor: AppColors.stepperTextColor,
            title: l10n.avgResponseTime,
            subtitle: performance.avgResponseTime ?? l10n.notAvailable,
          ),
          SizedBox(height: 12.h),
          _buildPerformanceItem(
            imagPath: AppImages.responseRate,
            iconColor: AppColors.liveColor,
            title: l10n.responseRate,
            subtitle: performance.responseRate ?? l10n.notAvailable,
          ),
          SizedBox(height: 12.h),
          _buildPerformanceItem(
            imagPath: AppImages.recently,
            iconColor: AppColors.intigoColor,
            title: l10n.lastResponded,
            subtitle: performance.lastResponded != null
                ? DateFormatter.formatTimeAgo(performance.lastResponded)
                : l10n.notAvailable,
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceItem({
    required String imagPath,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),

      decoration: BoxDecoration(
        color: AppColors.bgColor,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          Container(
            height: 36.h,
            width: 36.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.whiteColor.withValues(alpha: 0.70),
              shape: BoxShape.circle,
            ),
            child: Image.asset(imagPath, height: 18.h, width: 14.w),
          ),
          SizedBox(width: 12.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.profileSubtitle.copyWith(
                  fontSize: 12.sp,
                  color: AppColors.subtitleTextColor,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                subtitle,
                style: AppTextStyles.profileTitle.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.titleTextColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// -- About Card -----------------------------------------------------------------

class AboutCard extends StatefulWidget {
  final String about;

  const AboutCard({super.key, required this.about});

  @override
  State<AboutCard> createState() => _AboutCardState();
}

class _AboutCardState extends State<AboutCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.aboutLabel,
            style: AppTextStyles.profileTitle.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.titleTextColor,
            ),
          ),
          SizedBox(height: 12.h),
          LayoutBuilder(
            builder: (context, constraints) {
              final style = AppTextStyles.profileSubtitle.copyWith(
                fontSize: 14.sp,
                height: 1.5,
                color: AppColors.subtitleTextColor,
              );
              
              final span = TextSpan(text: widget.about, style: style);
              final tp = TextPainter(
                text: span,
                maxLines: 4,
                textDirection: TextDirection.ltr,
              );
              tp.layout(maxWidth: constraints.maxWidth);
              final isOverflowing = tp.didExceedMaxLines;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.about,
                    maxLines: _isExpanded ? null : 4,
                    overflow: _isExpanded ? null : TextOverflow.ellipsis,
                    style: style,
                  ),
                  if (isOverflowing || _isExpanded) ...[
                    SizedBox(height: 8.h),
                    InkWell(
                      onTap: () {
                        setState(() {
                          _isExpanded = !_isExpanded;
                        });
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _isExpanded ? l10n.readLess : l10n.readMore,
                            style: AppTextStyles.profileTitle.copyWith(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                              color: AppColors.primaryColor,
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Icon(
                            _isExpanded
                                ? Icons.keyboard_arrow_up
                                : Icons.arrow_forward_ios,
                            color: AppColors.primaryColor,
                            size: 14.sp,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

// -- Safety Tips Card -----------------------------------------------------------

class SafetyTipsCard extends StatelessWidget {
  const SafetyTipsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderOutlineColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.shield_outlined,
                color: AppColors.subtitleTextColor,
                size: 16.sp,
              ),
              SizedBox(width: 6.w),
              Text(
                l10n.safetyTipsTitle,
                style: AppTextStyles.profileTitle.copyWith(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.subtitleTextColor,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          _buildBulletPoint(l10n.safetyTip1),
          _buildBulletPoint(l10n.safetyTip2),
          _buildBulletPoint(l10n.safetyTip3),
          _buildBulletPoint(l10n.safetyTip4),
        ],
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(top: 6.h, right: 8.w, left: 4.w),
            width: 4.w,
            height: 4.w,
            decoration: const BoxDecoration(
              color: AppColors.subtitleTextColor,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.profileSubtitle.copyWith(
                fontSize: 11.sp,
                color: AppColors.subtitleTextColor,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -- Profile Options Bottom Sheet -----------------------------------------------

class ProfileOptionsBottomSheet extends StatelessWidget {
  const ProfileOptionsBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: EdgeInsets.only(
        top: 12.h,
        bottom: MediaQuery.of(context).padding.bottom + 16.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.ScrollColor,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ),
          SizedBox(height: 24.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  behavior: HitTestBehavior.opaque,
                  child: Image.asset(
                    AppImages.arrowleft,
                    height: 24.h,
                    width: 24.w,
                  ),
                ),
                SizedBox(width: 16.w),
                Text(l10n.options, style: AppTextStyles.headerText),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          _buildOptionItem(
            context: context,
            imagePath: AppImages.reportuser,
            label: "Report User",
            color: AppColors.blackTextColor,
            onTap: () {
              Navigator.pop(context);
              AppBottomSheet.show(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const ReportUserBottomSheet(),
              );
            },
          ),
          _buildOptionItem(
            context: context,
            imagePath: AppImages.blockuser,
            label: "Block User",
            color: AppColors.blackTextColor,
            onTap: () {
              Navigator.pop(context);
              showDialog(
                context: context,
                builder: (context) => ActionConfirmationDialog(
                  title: l10n.blockUser,
                  subtitle: l10n.blockUserConfirm,
                  isDestructive: true,
                  onYes: () {
                    Navigator.pop(context);
                  },
                ),
              );
            },
          ),
          SizedBox(height: 8.h),
        ],
      ),
    );
  }

  Widget _buildOptionItem({
    required BuildContext context,
    required String imagePath,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 42.w, vertical: 16.h),
        child: Row(
          children: [
            Image.asset(imagePath, height: 17.h, width: 17.w),
            SizedBox(width: 11.w),
            Text(
              label,
              style: AppTextStyles.bodyMedium19.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

// -- Profile Skeleton -----------------------------------------------------------

class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(bottom: 16.h),
            child: ProfileShimmer(width: 80.r, height: 80.r, radius: 40.r),
          ),
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.borderOutlineColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProfileShimmer(width: 150.w, height: 20.h),
                SizedBox(height: 16.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ProfileShimmer(width: 120.w, height: 16.h),
                    ProfileShimmer(width: 100.w, height: 16.h),
                  ],
                ),
                SizedBox(height: 12.h),
                ProfileShimmer(width: 100.w, height: 16.h),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.borderOutlineColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProfileShimmer(width: 120.w, height: 20.h),
                SizedBox(height: 16.h),
                ProfileShimmer(
                  width: double.infinity,
                  height: 50.h,
                  radius: 12.r,
                ),
                SizedBox(height: 12.h),
                ProfileShimmer(
                  width: double.infinity,
                  height: 50.h,
                  radius: 12.r,
                ),
                SizedBox(height: 12.h),
                ProfileShimmer(
                  width: double.infinity,
                  height: 50.h,
                  radius: 12.r,
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ProfileShimmer(width: 120.w, height: 20.h),
              ProfileShimmer(width: 60.w, height: 16.h),
            ],
          ),
          SizedBox(height: 16.h),
          GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              childAspectRatio: 0.62,
            ),
            itemCount: 2,
            itemBuilder: (context, index) {
              return ProfileShimmer(
                width: double.infinity,
                height: double.infinity,
                radius: 22.r,
              );
            },
          ),
        ],
      ),
    );
  }
}

// -- Shimmer Placeholder --------------------------------------------------------

class ProfileShimmer extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const ProfileShimmer({
    super.key,
    required this.width,
    required this.height,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.borderOutlineColor,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

// -- Section Header -------------------------------------------------------------

class SectionHeader extends StatelessWidget {
  final String title;
  final String countLabel;
  final VoidCallback onSeeAll;

  const SectionHeader({
    super.key,
    required this.title,
    required this.countLabel,
    required this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTextStyles.profileTitle.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.titleTextColor,
          ),
        ),
        GestureDetector(
          onTap: onSeeAll,
          child: Text(
            countLabel,
            style: AppTextStyles.profileSubtitle.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.stepperTextColor,
            ),
          ),
        ),
      ],
    );
  }
}

// -- Listings Grid --------------------------------------------------------------

class ListingsGrid extends StatelessWidget {
  final List<dynamic> items;
  final String tag;
  final String address;
  final String emptyText;

  const ListingsGrid({
    super.key,
    required this.items,
    required this.tag,
    required this.address,
    required this.emptyText,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (items.isEmpty) return Text(emptyText);

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: 0.62,
      ),
      itemCount: items.length > 2 ? 2 : items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return UniversalProductCard(
          id: item.id ?? '',
          title: item.aiAnalysis?.suggestedTitle ?? 'No Title',
          price: formatPrice(item.aiAnalysis?.estimatedMarketPrice),
          location: address,
          timeAgo: DateFormatter.formatTimeAgo(item.createdAt),
          tag: tag,
          imageUrl: (item.thumbnailUrl != null && item.thumbnailUrl!.isNotEmpty)
              ? ApiUrl.resolveUrl(item.thumbnailUrl!)
              : (item.extractedImages?.isNotEmpty == true
                  ? ApiUrl.resolveUrl(item.extractedImages!.first)
                  : AppImages.notfound),
          videoUrl: item.videoUrl,
          rawItem: item,
          onTap: () {
            final product = HomeProductData(
              id: item.id ?? '',
              title: item.aiAnalysis?.suggestedTitle ?? 'No Title',
              price: formatPrice(item.aiAnalysis?.estimatedMarketPrice),
              location: address,
              timeAgo: DateFormatter.formatTimeAgo(item.createdAt),
              tag: tag,
              imageUrl: (item.thumbnailUrl != null && item.thumbnailUrl!.isNotEmpty)
                  ? ApiUrl.resolveUrl(item.thumbnailUrl!)
                  : (item.extractedImages?.isNotEmpty == true
                      ? ApiUrl.resolveUrl(item.extractedImages!.first)
                      : AppImages.notfound),
              videoUrl: item.videoUrl,
            );
            Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute(
                builder: (_) => SpecificAdsScreen(product: product),
              ),
            );
          },
        );
      },
    );
  }
}
