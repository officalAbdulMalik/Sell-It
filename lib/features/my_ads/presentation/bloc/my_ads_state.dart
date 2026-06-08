import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';

abstract class MyAdsState {}

class MyAdsInitial extends MyAdsState {}

class MyAdsLoading extends MyAdsState {}

class MyAdsLoaded extends MyAdsState {
  final List<MyAdModel> ads;

  MyAdsLoaded({required this.ads});
}

class MyAdsFailure extends MyAdsState {
  final String message;

  MyAdsFailure({required this.message});
}
