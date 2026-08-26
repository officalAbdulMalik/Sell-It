import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/widgets/dialogs/action_confirmation_dialog.dart';
import 'package:cell_it/core/widgets/auto_play_video_preview.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/data/repository/my_ads_repository.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_event.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_event.dart';
import 'package:cell_it/features/my_ads/presentation/pages/my_ad_detail_screen.dart';
import 'package:cell_it/features/my_ads/presentation/pages/edit_ad_screen.dart';
import 'package:cell_it/features/my_ads/presentation/pages/promote_ad_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';

class MyAdCard extends StatefulWidget {
  final MyAdModel ad;

  const MyAdCard({super.key, required this.ad});

  @override
  State<MyAdCard> createState() => _MyAdCardState();
}

class _MyAdCardState extends State<MyAdCard> {
  bool _isDeleting = false;

  @override
  void didUpdateWidget(MyAdCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ad != widget.ad) {
      _isDeleting = false;
    }
  }

  bool get _isRejected => widget.ad.status.toLowerCase() == 'rejected';
  bool get _isPending => widget.ad.status.toLowerCase() == 'pending';
  bool get _isInactive => const {
    'inactive',
    'sold',
    'expired',
  }.contains(widget.ad.status.toLowerCase());

  @override
  Widget build(BuildContext context) {
    final ad = widget.ad;

    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    Widget cardContent = GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (context) =>
                  MyAdDetailBloc(repository: MyAdsRepository())
                    ..add(FetchMyAdDetail(ad.id)),
              child: MyAdDetailScreen(ad: ad),
            ),
          ),
        );
        if (result == true && context.mounted) {
          context.read<MyAdsBloc>().add(GetMyAdsRequested());
        }
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.titleTextColor.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.only(
            left: 16.w,
            top: 19.h,
            right: 22.w,
            bottom: 14.h,
          ),
          child: Builder(
            builder: (innerContext) {
              final bottomContent = Column(
                crossAxisAlignment: Responsive.isTablet(context)
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  // ── Rejected: Policy Violation box ────────────────────────────
                  if (_isRejected) ...[
                    SizedBox(height: 10.h),
                    _PolicyViolationBox(
                      title: ad.rejectionTitle ?? 'Policy Violation',
                      reason:
                          ad.rejectionReason ?? 'Fix the issues and resubmit.',
                    ),
                    SizedBox(height: 10.h),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _ResubmitButton(
                        onTap: () async {
                          if (_isDeleting) return;
                          setState(() {
                            _isDeleting = true;
                          });

                          try {
                            await MyAdsRepository().resubmitAd(ad.id);
                            if (mounted) {
                              context.read<MyAdsBloc>().add(
                                GetMyAdsRequested(),
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              setState(() {
                                _isDeleting = false;
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Failed to resubmit ad: $e'),
                                ),
                              );
                            }
                          }
                        },
                      ),
                    ),

                    // ── Pending: Edit Submission + Withdraw ───────────────────────
                  ] else if (_isPending) ...[
                    SizedBox(height: 12.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _ActionButton(
                          width: 120.w,
                          imagePath: AppImages.resubmit,
                          label: 'Edit Submission',
                          onTap: () async {
                            final result =
                                await Navigator.of(
                                  context,
                                  rootNavigator: true,
                                ).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        EditAdScreenProvider(adId: ad.id),
                                  ),
                                );
                            if (result == true) {
                              context.read<MyAdsBloc>().add(
                                GetMyAdsRequested(),
                              );
                            }
                          },
                          containerColor: AppColors.containercolor,
                          isOutlined: true,
                        ),
                        SizedBox(width: 10.w),
                        _WithdrawButton(
                          onTap: () {
                            if (_isDeleting) return;
                            showDialog(
                              context: context,
                              builder: (dialogContext) => ActionConfirmationDialog(
                                title: 'Withdraw Ad',
                                subtitle:
                                    'Are you sure you want to withdraw from\nthis Ad?',
                                isDestructive: true,
                                onYes: () async {
                                  setState(() {
                                    _isDeleting = true;
                                  });

                                  try {
                                    await MyAdsRepository().withdrawAd(ad.id);
                                    if (mounted) {
                                      setState(() {
                                        _isDeleting = false;
                                      });
                                      context.read<MyAdsBloc>().add(
                                        GetMyAdsRequested(),
                                      );
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      setState(() {
                                        _isDeleting = false;
                                      });
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Failed to withdraw ad: $e',
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                },
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    // ── Inactive: Reactivate + Duplicate + Delete ──────────────────
                  ] else if (_isInactive) ...[
                    SizedBox(height: 12.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _InactiveButton(
                          width: 95.w,
                          imagePath: AppImages.reactive,
                          label: 'Reactivate',
                          containercolor: const Color(0xFFCDFAD8),
                          color: const Color(0xFF22C55E),
                          onTap: () async {
                            if (_isDeleting) return;
                            setState(() {
                              _isDeleting = true;
                            });

                            try {
                              await MyAdsRepository().reactivateAd(ad.id);
                              if (mounted) {
                                setState(() {
                                  _isDeleting = false;
                                });
                                context.read<MyAdsBloc>().add(
                                  GetMyAdsRequested(),
                                );
                              }
                            } catch (e) {
                              if (mounted) {
                                setState(() {
                                  _isDeleting = false;
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Failed to reactivate ad: $e',
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                        SizedBox(width: 8.w),
                        _InactiveButton(
                          width: 95.w,
                          imagePath: AppImages.dublicate,
                          label: 'Duplicate',
                          color: AppColors.stepperTextColor,
                          containercolor: AppColors.containercolor,
                          isOutlined: true,
                          onTap: () async {
                            if (_isDeleting) return;
                            setState(() {
                              _isDeleting = true;
                            });

                            try {
                              final response = await MyAdsRepository()
                                  .duplicateAd(ad.id);

                              if (mounted) {
                                if (response['success'] == true) {
                                  setState(() {
                                    _isDeleting = false;
                                  });
                                  // Refresh the ads list
                                  context.read<MyAdsBloc>().add(
                                    GetMyAdsRequested(),
                                  );
                                } else {
                                  setState(() {
                                    _isDeleting = false;
                                  });
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        response['message'] ??
                                            'Failed to duplicate ad',
                                      ),
                                    ),
                                  );
                                }
                              }
                            } catch (e) {
                              if (mounted) {
                                setState(() {
                                  _isDeleting = false;
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Error duplicating ad: $e'),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                        SizedBox(width: 8.w),
                        _InactiveButton(
                          width: 95.w,
                          imagePath: AppImages.deleteAd,
                          label: 'Delete',
                          color: AppColors.redColor1,
                          containercolor: AppColors.bannerColor1,
                          onTap: () {
                            if (_isDeleting) return;
                            showDialog(
                              context: context,
                              builder: (dialogContext) => ActionConfirmationDialog(
                                title: 'Delete Ad',
                                subtitle:
                                    'Are you sure you want to delete this\nAd?',
                                isDestructive: true,
                                onYes: () async {
                                  setState(() {
                                    _isDeleting = true;
                                  });

                                  try {
                                    await MyAdsRepository().deleteAd(ad.id);
                                    if (mounted) {
                                      setState(() {
                                        _isDeleting = false;
                                      });
                                      context.read<MyAdsBloc>().add(
                                        GetMyAdsRequested(),
                                      );
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      setState(() {
                                        _isDeleting = false;
                                      });
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Failed to delete ad: $e',
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                },
                              ),
                            );
                          },
                        ),
                      ],
                    ),

                    // ── Active: stats + Edit + Promote ──────────────────────────────
                  ] else ...[
                    SizedBox(height: 10.h),
                    Builder(
                      builder: (innerContext) {
                        final statsContent = Row(
                          children: [
                            _StatItem(
                              imagePath: AppImages.eyeGrey,
                              value: _formatCount(ad.views),
                            ),
                            SizedBox(width: 14.w),
                            _StatItem(
                              imagePath: AppImages.saveGrey,
                              value: _formatCount(ad.likes),
                            ),
                            SizedBox(width: 14.w),
                            _StatItem(
                              imagePath: AppImages.chatGrey,
                              value: _formatCount(ad.comments),
                            ),
                            SizedBox(width: 14.w),
                            _StatItem(
                              imagePath: AppImages.downloadGrey,
                              value: _formatCount(ad.shares),
                            ),
                          ],
                        );

                        final buttonsContent = SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _ActionButton(
                                width: 80.w,
                                imagePath: AppImages.resubmit,
                                label: 'Edit',
                                containerColor: const Color(0xFFD5E9FF),
                                textColor: const Color(0xFF4C6FFF),
                                onTap: () async {
                                  final result =
                                      await Navigator.of(
                                        context,
                                        rootNavigator: true,
                                      ).push(
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              EditAdScreenProvider(adId: ad.id),
                                        ),
                                      );
                                  if (result == true) {
                                    context.read<MyAdsBloc>().add(
                                      GetMyAdsRequested(),
                                    );
                                  }
                                },
                                isOutlined: true,
                              ),
                              SizedBox(width: 10.w),
                              _ActionButton(
                                width: 80.w,
                                imagePath: AppImages.boster,
                                containerColor: const Color(0xFFFFE4CA),
                                textColor: const Color(0xFFED6F21),
                                label: 'Promote',
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => PromoteAdScreen(ad: ad),
                                    ),
                                  );
                                },
                                isOutlined: false,
                              ),
                              SizedBox(width: 10.w),
                              _ActionButton(
                                width:
                                    widget.ad.status.toLowerCase() == 'paused'
                                    ? 95.w
                                    : 80.w,
                                iconData:
                                    widget.ad.status.toLowerCase() == 'paused'
                                    ? Icons.play_arrow
                                    : Icons.pause,
                                label:
                                    widget.ad.status.toLowerCase() == 'paused'
                                    ? 'Unpause'
                                    : 'Pause',
                                containerColor: AppColors.containercolor,
                                onTap: () async {
                                  if (_isDeleting) return;
                                  setState(() {
                                    _isDeleting = true;
                                  });

                                  try {
                                    await MyAdsRepository().pauseAd(ad.id);
                                    if (mounted) {
                                      setState(() {
                                        _isDeleting = false;
                                      });
                                      context.read<MyAdsBloc>().add(
                                        GetMyAdsRequested(),
                                      );
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      setState(() {
                                        _isDeleting = false;
                                      });
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Failed to pause ad: $e',
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                },
                                isOutlined: true,
                              ),
                              SizedBox(width: 10.w),
                              _ActionButton(
                                width: 90.w,
                                iconData: Icons.check_circle_outline,
                                label: 'Mark Sold',
                                containerColor: AppColors.containercolor,
                                onTap: () async {
                                  if (_isDeleting) return;
                                  setState(() {
                                    _isDeleting = true;
                                  });

                                  try {
                                    await MyAdsRepository().markAdSold(ad.id);
                                    if (mounted) {
                                      setState(() {
                                        _isDeleting = false;
                                      });
                                      context.read<MyAdsBloc>().add(
                                        GetMyAdsRequested(),
                                      );
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      setState(() {
                                        _isDeleting = false;
                                      });
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Failed to mark ad as sold: $e',
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                },
                                isOutlined: true,
                              ),
                            ],
                          ),
                        );

                        if (Responsive.isTablet(context)) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              statsContent,
                              Flexible(child: buttonsContent),
                            ],
                          );
                        } else {
                          return Column(
                            children: [
                              statsContent,
                              SizedBox(height: 12.h),
                              buttonsContent,
                            ],
                          );
                        }
                      },
                    ),
                  ],
                ],
              );

              final adInfoContent = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Price
                      Expanded(
                        child: Text(
                          ad.price,
                          style: AppTextStyles.title2.copyWith(
                            fontSize: isLandscape ? 16.sp : null,
                            color: AppColors.blackTextColor,
                          ),
                        ),
                      ),
                      // Status chip (shows condition if available, otherwise status)
                      _StatusBadge(status: ad.status),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  // Title
                  Text(
                    ad.title,
                    style: AppTextStyles.cardText2.copyWith(
                      fontSize: isLandscape ? 11.sp : 14.sp,
                      color: AppColors.blackColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 3.h),
                  // Location
                  Row(
                    children: [
                      Image.asset(
                        color: AppColors.cardLightTextColor,
                        AppImages.locationIcon,
                        height: 12.h,
                        width: 12.w,
                      ),
                      SizedBox(width: 1.w),
                      Text(
                        ad.location,
                        style: AppTextStyles.bodyMedium20.copyWith(
                          fontSize: isLandscape ? 10.sp : null,
                          color: AppColors.cardLightTextColor,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        '• ${ad.date}',
                        style: AppTextStyles.bodyMedium20.copyWith(
                          fontSize: isLandscape ? 10.sp : 11.sp,
                          color: AppColors.cardLightTextColor,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  // Category & ad number
                  Row(
                    children: [
                      Image.asset(
                        color: AppColors.cardLightTextColor,
                        AppImages.categoryIcon,
                        height: 12.h,
                        width: 12.w,
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: Text(
                          '${ad.category}  ·  ${ad.adNumber}',
                          style: AppTextStyles.bodyMedium20.copyWith(
                            fontSize: isLandscape ? 10.sp : 11.sp,
                            color: AppColors.cardLightTextColor,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (Responsive.isTablet(context)) ...[
                    const Spacer(),
                    bottomContent,
                  ],
                ],
              );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Image with optional FEATURED/TRENDING badge
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12.r),
                              child: SizedBox(
                                height: Responsive.isTablet(context)
                                    ? 140.h
                                    : 100.h,
                                width: Responsive.isTablet(context)
                                    ? 140.w
                                    : 100.w,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Builder(
                                      builder: (context) {
                                        final String displayImage =
                                            (ad.thumbnailUrl != null &&
                                                    ad.thumbnailUrl!.isNotEmpty)
                                                ? ad.thumbnailUrl!
                                                : ad.imageUrl;
                                        if (displayImage.isEmpty) {
                                          return Container(
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF3F4F6),
                                              borderRadius:
                                                  BorderRadius.circular(12.r),
                                            ),
                                            child: Icon(
                                              Icons
                                                  .image_not_supported_outlined,
                                              color:
                                                  AppColors.cardLightTextColor,
                                              size: 28.sp,
                                            ),
                                          );
                                        }
                                        return CachedNetworkImage(
                                          imageUrl:
                                              ApiUrl.resolveUrl(displayImage),
                                          fit: BoxFit.cover,
                                          fadeInDuration: Duration.zero,
                                          fadeOutDuration: Duration.zero,
                                          placeholderFadeInDuration:
                                              Duration.zero,
                                          errorWidget: (context, url, error) =>
                                              Container(
                                                decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xFFF3F4F6),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          12.r),
                                                ),
                                                child: Icon(
                                                  Icons
                                                      .image_not_supported_outlined,
                                                  color: AppColors
                                                      .cardLightTextColor,
                                                  size: 28.sp,
                                                ),
                                              ),
                                        );
                                      },
                                    ),
                                    if (ad.videoUrl != null &&
                                        ad.videoUrl!.isNotEmpty)
                                      AutoPlayVideoPreview(
                                        videoUrl: ad.videoUrl!,
                                        visibilityKey: 'my-ad-card-${ad.id}',
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            if (ad.badge != null) _BadgeLabel(badge: ad.badge!),
                          ],
                        ),
                        SizedBox(width: 16.w),
                        Expanded(child: adInfoContent),
                      ],
                    ),
                  ),
                  if (!Responsive.isTablet(context)) bottomContent,
                ],
              );
            },
          ),
        ),
      ),
    );

    if (_isDeleting) {
      return Shimmer.fromColors(
        baseColor: Colors.grey[300] ?? Colors.grey,
        highlightColor: Colors.grey[100] ?? Colors.white,
        child: AbsorbPointer(child: cardContent),
      );
    }
    return cardContent;
  }

  String _formatCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return count.toString();
  }
}

// ── Rejection reason box (dynamic title) ───────────────────────────────────
class _PolicyViolationBox extends StatelessWidget {
  final String title;
  final String reason;
  const _PolicyViolationBox({required this.title, required this.reason});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.bannerColor1,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(AppImages.violation, height: 13.h, width: 13.w),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.descriptions2.copyWith(
                    color: AppColors.redColor1,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  reason,
                  style: AppTextStyles.bodyMedium20.copyWith(
                    color: AppColors.redColor1,
                    fontSize: 11.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Resubmit button ─────────────────────────────────────────────────────────
class _ResubmitButton extends StatelessWidget {
  final VoidCallback onTap;
  const _ResubmitButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 25.h,
        width: 100.w,
        decoration: BoxDecoration(
          color: AppColors.containercolor,
          // border: Border.all(color: AppColors.TextFieldHintColor),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(AppImages.resubmit, height: 13.h, width: 13.w),
            SizedBox(width: 5.w),
            Text(
              'Resubmit',
              style: AppTextStyles.bodyMedium20.copyWith(
                color: AppColors.stepperTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Badge (FEATURED / TRENDING) ────────────────────────────────────────────
class _BadgeLabel extends StatelessWidget {
  final String badge;
  const _BadgeLabel({required this.badge});

  @override
  Widget build(BuildContext context) {
    final isFeatured = badge.toLowerCase() == 'featured';
    final color = isFeatured
        ? const Color(0xFFFF9500)
        : const Color(0xFFFF3B30);

    return Positioned(
      top: 0,
      left: 0,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.isTablet(context) ? 22 : 6.w,
          vertical: Responsive.isTablet(context) ? 8.h : 6.h,
        ),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(12.r),
            bottomRight: Radius.circular(8.r),
          ),
        ),
        child: Text(
          badge.toUpperCase(),
          style: AppTextStyles.cardText1.copyWith(
            fontSize: Responsive.isTablet(context) ? 11.sp : 9.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

// ── Status chip ────────────────────────────────────────────────────────────
class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color text;

    switch (status.toLowerCase()) {
      case 'active':
        bg = AppColors.stepperTextColor;
        text = AppColors.whiteColor;
        break;
      case 'pending':
        bg = AppColors.stepperTextColor;
        text = AppColors.whiteColor;
        break;
      case 'rejected':
        bg = AppColors.stepperTextColor;
        text = AppColors.whiteColor;
        break;
      case 'sold':
        bg = AppColors.stepperTextColor;
        text = AppColors.whiteColor;
        break;
      case 'expired':
        bg = AppColors.stepperTextColor;
        text = AppColors.whiteColor;
        break;
      case 'paused':
        bg = AppColors.stepperTextColor;
        text = AppColors.whiteColor;
        break;
      case 'inactive':
        bg = AppColors.stepperTextColor;
        text = AppColors.stepperTextColor;
        break;
      default:
        bg = AppColors.stepperTextColor;
        text = AppColors.whiteColor;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.5.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999.r),
      ),
      child: Text(
        status.toUpperCase(),
        style: AppTextStyles.cardText1.copyWith(
          color: text,
          fontSize: 8.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ── Stat item ──────────────────────────────────────────────────────────────
class _StatItem extends StatelessWidget {
  final String imagePath;
  final String value;
  const _StatItem({required this.imagePath, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset(imagePath, height: 14.h, width: 13.w),
        SizedBox(width: 2.w),
        Text(
          value,
          style: AppTextStyles.bodyMedium20.copyWith(
            color: AppColors.blackColor,
            fontSize: 11.sp,
          ),
        ),
      ],
    );
  }
}

// ── Action button ──────────────────────────────────────────────────────────
class _ActionButton extends StatelessWidget {
  final String? imagePath;
  final IconData? iconData;
  final String label;
  final VoidCallback onTap;
  final bool isOutlined;
  final Color containerColor;
  final double? width;
  final Color? textColor;

  const _ActionButton({
    this.imagePath,
    this.iconData,
    required this.label,
    required this.onTap,
    required this.isOutlined,
    required this.containerColor,
    this.width,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: isLandscape ? 28 : 25.h,
        width: width != null ? (isLandscape ? width! * 0.7 : width) : null,
        decoration: BoxDecoration(
          color: containerColor,
          borderRadius: BorderRadius.circular(7.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (imagePath != null)
              Image.asset(
                imagePath!,
                height: isLandscape ? 12 : 13.h,
                width: isLandscape ? 12 : 13.w,
              )
            else if (iconData != null)
              Icon(
                iconData,
                size: isLandscape ? 12.sp : 13.sp,
                color: isOutlined
                    ? AppColors.titleTextColor
                    : AppColors.stepperTextColor,
              ),
            SizedBox(width: 5.w),
            Text(
              label,
              style: AppTextStyles.bodyMedium22.copyWith(
                fontSize: isLandscape ? 10.sp : null,
                color:
                    textColor ??
                    (isOutlined
                        ? AppColors.titleTextColor
                        : AppColors.stepperTextColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Withdraw button (red-tinted) ────────────────────────────────────────────
class _WithdrawButton extends StatelessWidget {
  final VoidCallback onTap;
  const _WithdrawButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: isLandscape ? 28 : 25.h,
        width: isLandscape ? 85 : 100.w,
        decoration: BoxDecoration(
          color: AppColors.redColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cancel_outlined,
              size: isLandscape ? 12.sp : 15.sp,
              color: AppColors.redColor,
            ),
            SizedBox(width: 5.w),
            Text(
              'Withdraw',
              style: AppTextStyles.descriptions2.copyWith(
                fontSize: isLandscape ? 11.sp : null,
                color: AppColors.redColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Inactive 3-button widget ────────────────────────────────────────────────
class _InactiveButton extends StatelessWidget {
  final String imagePath;
  final String label;
  final Color color;
  final Color containercolor;
  final double? width;

  final bool isOutlined;
  final VoidCallback onTap;

  const _InactiveButton({
    required this.imagePath,
    required this.containercolor,
    required this.label,
    required this.color,
    this.width,
    required this.onTap,
    this.isOutlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: isLandscape ? 28 : 25.h,
        width: width != null ? (isLandscape ? width! * 0.7 : width) : null,
        decoration: BoxDecoration(
          color: containercolor,
          borderRadius: BorderRadius.circular(7.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              imagePath,
              height: isLandscape ? 12 : 13.h,
              width: isLandscape ? 12 : 13.w,
            ),
            SizedBox(width: 4.w),
            Text(
              label,
              style: AppTextStyles.bodyMedium22.copyWith(
                fontSize: isLandscape ? 10.sp : null,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
