import 'dart:developer';

import 'package:cell_it/core/utils/app_snack_bar.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ads_barrel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class MyAdsScreen extends StatefulWidget {
  final void Function(int index)? onNavigateTab;

  const MyAdsScreen({super.key, this.onNavigateTab});

  @override
  State<MyAdsScreen> createState() => _MyAdsScreenState();
}

class _MyAdsScreenState extends State<MyAdsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _tabletGlobalSearchController =
      TextEditingController();
  String _searchQuery = '';
  MyAdModel? _selectedAd;

  final List<String> _tabs = [
    'All',
    'Active',
    'Pending',
    'Rejected',
    'Inactive',
  ];
  String getGreeting() {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return context.l10n.goodMorning;
    } else if (hour < 17) {
      return context.l10n.goodAfternoonPlain;
    } else {
      return context.l10n.goodEvening;
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _tabletGlobalSearchController.dispose();
    super.dispose();
  }

  static const _inactiveStatuses = {'inactive', 'sold', 'expired', 'paused'};

  List<MyAdModel> _filterAds(List<MyAdModel> ads) {
    final tab = _tabs[_tabController.index].toLowerCase();
    List<MyAdModel> filtered;

    if (tab == 'all') {
      filtered = ads;
    } else if (tab == 'inactive') {
      filtered = ads
          .where((a) => _inactiveStatuses.contains(a.status.toLowerCase()))
          .toList();
    } else {
      filtered = ads.where((a) => a.status.toLowerCase() == tab).toList();
    }

    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where(
            (a) =>
                a.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                a.price.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                a.category.toLowerCase().contains(_searchQuery.toLowerCase()),
          )
          .toList();
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.bgColor,
      body: SafeArea(
        child: BlocListener<MyAdsBloc, MyAdsState>(
          listener: (context, state) {
            if (state is MyAdsFailure) {
              AppSnackBar.showError(context, state.message);
            } else if (state is MyAdsActionFailure) {
              AppSnackBar.showError(context, state.message);
            }
          },
          child: BlocBuilder<MyAdsBloc, MyAdsState>(
            builder: (context, state) {
              final filteredAds = state is MyAdsLoaded
                  ? _filterAds(state.ads)
                  : <MyAdModel>[];

              if (isTablet) {
                return TabletMyAdsView(
                  tabController: _tabController,
                  searchController: _searchController,
                  tabletGlobalSearchController: _tabletGlobalSearchController,
                  onSearchChanged: (v) => setState(() => _searchQuery = v),
                  tabs: _tabs,
                  state: state,
                  filteredAds: filteredAds,
                  selectedAd: _selectedAd,
                  onAdSelected: (ad) => setState(() => _selectedAd = ad),
                  onNavigateTab: widget.onNavigateTab,
                );
              }

              return MobileMyAdsView(
                tabController: _tabController,
                searchController: _searchController,
                onSearchChanged: (v) => setState(() => _searchQuery = v),
                tabs: _tabs,
                state: state,
                greeting: getGreeting(),
                filteredAds: filteredAds,
              );
            },
          ),
        ),
      ),
    );
  }
}
