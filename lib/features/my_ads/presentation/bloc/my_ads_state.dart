import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';

import 'package:cell_it/features/my_ads/data/models/my_ads_response_model.dart';

abstract class MyAdsState {}

class MyAdsInitial extends MyAdsState {}

class MyAdsLoading extends MyAdsState {}

class MyAdsLoaded extends MyAdsState {
  final List<MyAdModel> ads;
  final MyAdsOverview? overview;

  MyAdsLoaded({required this.ads, this.overview});
}

class MyAdsFailure extends MyAdsState {
  final String message;

  MyAdsFailure({required this.message});
}
