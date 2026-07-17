import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_state.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_event.dart';
import 'package:cell_it/features/ad_details/presentation/bloc/recommended_ads_bloc/recommended_ads_bloc.dart';
import 'package:cell_it/features/ad_details/presentation/bloc/recommended_ads_bloc/recommended_ads_event.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/status_based_layout.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_detail/standard_layout.dart';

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

    return BlocProvider(
      create: (context) {
        final id = widget.ad.id.isNotEmpty
            ? widget.ad.id
            : '6a2109c098ab72505f75ba47';
        return RecommendedAdsBloc()..add(FetchRecommendedAds(id));
      },
      child: BlocListener<MyAdDetailBloc, MyAdDetailState>(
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
        child: ad.status == 'rejected' || ad.status == 'pending'
            ? StatusBasedLayout(ad: ad, tabController: _tabController)
            : StandardLayout(
                ad: ad,
                tabController: _tabController,
                tabs: _tabs,
              ),
      ),
    );
  }
}
