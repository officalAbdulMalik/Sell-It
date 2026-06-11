import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:equatable/equatable.dart';

// ── Events ───────────────────────────────────────────────────────────────────

abstract class HomeFeedEvent extends Equatable {
  const HomeFeedEvent();

  @override
  List<Object?> get props => [];
}

class HomeFeedFetchRequested extends HomeFeedEvent {
  const HomeFeedFetchRequested();
}

// ── States ───────────────────────────────────────────────────────────────────

abstract class HomeFeedState extends Equatable {
  const HomeFeedState();

  @override
  List<Object?> get props => [];
}

class HomeFeedInitial extends HomeFeedState {
  const HomeFeedInitial();
}

class HomeFeedLoading extends HomeFeedState {
  const HomeFeedLoading();
}

class HomeFeedLoaded extends HomeFeedState {
  final List<FeedItemModel> recentlyViewed;
  final List<FeedItemModel> popularProducts;

  /// Items that belong to one of the known home-section categories,
  /// keyed by the display name (e.g. 'Electronics', 'Phones').
  /// Ordered according to the fixed category row order.
  final Map<String, List<FeedItemModel>> knownCategories;

  /// Items whose API category doesn't map to any known section.
  final Map<String, List<FeedItemModel>> otherCategories;

  const HomeFeedLoaded({
    required this.recentlyViewed,
    required this.popularProducts,
    required this.knownCategories,
    required this.otherCategories,
  });

  @override
  List<Object?> get props =>
      [recentlyViewed, popularProducts, knownCategories, otherCategories];
}


class HomeFeedError extends HomeFeedState {
  final String message;

  const HomeFeedError(this.message);

  @override
  List<Object?> get props => [message];
}
