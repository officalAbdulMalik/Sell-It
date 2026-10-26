import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/data/models/my_ads_response_model.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';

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

/// An action on an ad (delete, mark sold) failed. The list is still loaded
/// (rolled back), so the UI keeps showing it and only surfaces [message].
class MyAdsActionFailure extends MyAdsLoaded {
  final String message;

  MyAdsActionFailure({
    required super.ads,
    super.overview,
    required this.message,
  });
}

class DuplicateAdLoading extends MyAdsState {}

class DuplicateAdSuccess extends MyAdsState {
  final AnalyzeVideoResponseModel data;
  DuplicateAdSuccess({required this.data});
}

class DuplicateAdFailure extends MyAdsState {
  final String message;
  DuplicateAdFailure({required this.message});
}
