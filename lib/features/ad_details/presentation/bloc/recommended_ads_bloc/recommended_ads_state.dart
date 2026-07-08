import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:equatable/equatable.dart';

abstract class RecommendedAdsState extends Equatable {
  const RecommendedAdsState();

  @override
  List<Object> get props => [];
}

class RecommendedAdsInitial extends RecommendedAdsState {}

class RecommendedAdsLoading extends RecommendedAdsState {}

class RecommendedAdsLoaded extends RecommendedAdsState {
  final List<FeedItemModel> ads;
  const RecommendedAdsLoaded(this.ads);

  @override
  List<Object> get props => [ads];
}

class RecommendedAdsError extends RecommendedAdsState {
  final String message;
  const RecommendedAdsError(this.message);

  @override
  List<Object> get props => [message];
}
