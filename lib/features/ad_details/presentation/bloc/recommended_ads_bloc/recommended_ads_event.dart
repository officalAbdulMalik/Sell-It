import 'package:equatable/equatable.dart';

abstract class RecommendedAdsEvent extends Equatable {
  const RecommendedAdsEvent();

  @override
  List<Object> get props => [];
}

class FetchRecommendedAds extends RecommendedAdsEvent {
  final String adId;
  const FetchRecommendedAds(this.adId);

  @override
  List<Object> get props => [adId];
}
