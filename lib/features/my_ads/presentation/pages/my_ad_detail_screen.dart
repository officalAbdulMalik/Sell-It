import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/core/utils/app_snack_bar.dart';
import 'package:cell_it/core/utils/share_helper.dart';
import 'package:cell_it/core/widgets/dialogs/action_confirmation_dialog.dart';
import 'package:cell_it/features/ad_details/presentation/bloc/recommended_ads_bloc/recommended_ads_bloc.dart';
import 'package:cell_it/features/ad_details/presentation/bloc/recommended_ads_bloc/recommended_ads_event.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_event.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_state.dart';
import 'package:cell_it/features/my_ads/presentation/pages/edit_ad_screen.dart';
import 'package:cell_it/features/my_ads/presentation/pages/promote_ad_screen.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ads_barrel.dart';

class MyAdDetailScreen extends StatefulWidget {
  final MyAdModel ad;
  final VoidCallback? onBackTap;

  const MyAdDetailScreen({super.key, required this.ad, this.onBackTap});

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
      _tabs = ['Overview', 'Details'];
    } else {
      _tabs = ['Analytics', 'Overview', 'Details'];
    }
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    VideoPlayerWidget.pauseAll();
    _tabController.dispose();
    super.dispose();
  }

  void _navigateToEdit(BuildContext context, MyAdModel ad) async {
    VideoPlayerWidget.pauseAll();
    final result = await Navigator.of(
      context,
      rootNavigator: true,
    ).push(MaterialPageRoute(builder: (_) => EditAdScreen(adId: ad.id)));
    VideoPlayerWidget.resumeAll();
    if (result == true && context.mounted) {
      context.read<MyAdDetailBloc>().add(FetchMyAdDetail(ad.id));
      try {
        context.read<MyAdsBloc>().add(GetMyAdsRequested());
      } catch (_) {}
    }
  }

  Future<void> _onPromote(BuildContext context, MyAdModel ad) async {
    VideoPlayerWidget.pauseAll();
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PromoteAdScreen(ad: ad)),
    );
    VideoPlayerWidget.resumeAll();
  }

  void _onShare(BuildContext context, MyAdModel ad) {
    ShareHelper.shareAd(
      context: context,
      imageUrl: ad.imageUrl,
      text:
          'Check out this amazing product: ${ad.title} for ${ad.price} on Sell It!\n\nTap the link below to view it in the app:\nhttps://cell-it-7ba63.web.app/ad/${ad.id}',
    );
  }

  void _onDelete(BuildContext context, String adId) {
    final detailBloc = context.read<MyAdDetailBloc>();
    showDialog(
      context: context,
      builder: (dialogContext) => ActionConfirmationDialog(
        title: 'Delete Ad',
        subtitle: 'Are you sure you want to delete this\nAd?',
        isDestructive: true,
        onYes: () {
          detailBloc.add(DeleteAdEvent(adId));
        },
      ),
    );
  }

  String _formatDate(String? isoString) {
    if (isoString == null || isoString.isEmpty) return 'Jan 2022';
    try {
      final date = DateTime.parse(isoString);
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return 'Jan 2022';
    }
  }

  Widget _buildTabBody(
    int index,
    MyAdModel ad,
    MyAdDetailResponseModel? detailResponse,
  ) {
    switch (index) {
      case 0:
        return AnalyticsTab(
          key: ValueKey('analytics_${detailResponse != null ? detailResponse.weeklyData.length : "empty"}'),
          ad: ad,
          detailResponse: detailResponse,
        );
      case 1:
        return OverviewTab(
          key: const ValueKey('overview'),
          ad: ad,
          detailResponse: detailResponse,
        );
      case 2:
        return DetailsTab(
          key: const ValueKey('details'),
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
        return RejectedOverviewTab(key: const ValueKey('overview_rej'), ad: ad);
      case 1:
        return DetailsTab(key: const ValueKey('details_rej'), ad: ad);
      default:
        return const SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ad = widget.ad;
    final recommendedAdId = ad.id.isNotEmpty
        ? ad.id
        : '6a2109c098ab72505f75ba47';

    return BlocProvider(
      create: (_) =>
          RecommendedAdsBloc()..add(FetchRecommendedAds(recommendedAdId)),
      child: BlocListener<MyAdDetailBloc, MyAdDetailState>(
        listener: (context, state) {
          if (state is MyAdDetailActionSuccess) {
            // Pause / reactivate are silent: the status badge already changes.
            if (!state.isPaused && !state.isReactivated) {
              AppSnackBar.showSuccess(context, state.message);
            }
            if (state.isDeleted ||
                state.message.toLowerCase().contains('delete')) {
              try {
                context.read<MyAdsBloc>().add(RemoveAdLocally(adId: ad.id));
              } catch (_) {}

              if (widget.onBackTap != null) {
                widget.onBackTap!();
              } else if (Navigator.canPop(context)) {
                Navigator.pop(context, true);
              }
            } else if (state.isSold ||
                state.message.toLowerCase().contains('sold')) {
              try {
                context.read<MyAdsBloc>().add(MarkAdSoldLocally(adId: ad.id));
                context.read<MyAdsBloc>().add(GetMyAdsRequested());
              } catch (_) {}

              if (widget.onBackTap != null) {
                widget.onBackTap!();
              } else if (Navigator.canPop(context)) {
                Navigator.pop(context, 'sold');
              }
            } else if (state.isPaused ||
                state.message.toLowerCase().contains('pause')) {
              try {
                context.read<MyAdsBloc>().add(
                      UpdateAdStatusLocally(adId: ad.id, status: 'paused'),
                    );
                context.read<MyAdsBloc>().add(GetMyAdsRequested());
              } catch (_) {}
            } else if (state.isReactivated ||
                state.message.toLowerCase().contains('reactivat')) {
              try {
                context.read<MyAdsBloc>().add(
                      UpdateAdStatusLocally(adId: ad.id, status: 'active'),
                    );
                context.read<MyAdsBloc>().add(GetMyAdsRequested());
              } catch (_) {}
            }
          } else if (state is MyAdDetailActionError) {
            AppSnackBar.showError(context, state.message);
          }
        },
        child: Responsive.isTablet(context)
            ? TabletMyAdDetailView(
                ad: ad,
                tabController: _tabController,
                tabs: _tabs,
                onBackTap: widget.onBackTap,
                onNavigateToEdit: () => _navigateToEdit(context, ad),
                onPromote: () => _onPromote(context, ad),
                onShare: () => _onShare(context, ad),
                onPause: () =>
                    context.read<MyAdDetailBloc>().add(PauseAdEvent(ad.id)),
                onReactivate: () => context.read<MyAdDetailBloc>().add(
                  ReactivateAdEvent(ad.id),
                ),
                onMarkSold: () =>
                    context.read<MyAdDetailBloc>().add(MarkAdSoldEvent(ad.id)),
                onDelete: () => _onDelete(context, ad.id),
                formatDate: _formatDate,
                buildTabBody: _buildTabBody,
                buildRejectedTabBody: _buildRejectedTabBody,
              )
            : MobileMyAdDetailView(
                ad: ad,
                tabController: _tabController,
                tabs: _tabs,
                onNavigateToEdit: () => _navigateToEdit(context, ad),
                onPromote: () => _onPromote(context, ad),
                onShare: () => _onShare(context, ad),
                onPause: () =>
                    context.read<MyAdDetailBloc>().add(PauseAdEvent(ad.id)),
                onReactivate: () => context.read<MyAdDetailBloc>().add(
                  ReactivateAdEvent(ad.id),
                ),
                onMarkSold: () =>
                    context.read<MyAdDetailBloc>().add(MarkAdSoldEvent(ad.id)),
                onDelete: () => _onDelete(context, ad.id),
                buildTabBody: _buildTabBody,
                buildRejectedTabBody: _buildRejectedTabBody,
              ),
      ),
    );
  }
}
