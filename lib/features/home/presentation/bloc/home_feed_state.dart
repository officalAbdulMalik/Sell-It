import 'dart:async';

import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:equatable/equatable.dart';

// ── Events ───────────────────────────────────────────────────────────────────

abstract class HomeFeedEvent extends Equatable {
  const HomeFeedEvent();

  @override
  List<Object?> get props => [];
}

class HomeFeedFetchRequested extends HomeFeedEvent {
  final String? searchQuery;

  /// Completed when this fetch finishes (success or error), so
  /// pull-to-refresh can keep its spinner up until then.
  final Completer<void>? completer;

  const HomeFeedFetchRequested({this.searchQuery, this.completer});

  @override
  List<Object?> get props => [searchQuery];
}

class HomeFeedAdMetricsUpdated extends HomeFeedEvent {
  final String adId;
  final Map<String, dynamic> metrics;

  const HomeFeedAdMetricsUpdated(this.adId, this.metrics);

  @override
  List<Object?> get props => [adId, metrics];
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
  final String searchQuery;
  final List<FeedItemModel> recentlyViewed;
  final List<FeedItemModel> popularProducts;

  /// Items that belong to one of the known home-section categories,
  /// keyed by the display name (e.g. 'Electronics', 'Phones').
  /// Ordered according to the fixed category row order.
  final Map<String, List<FeedItemModel>> knownCategories;

  /// Items whose API category doesn't map to any known section.
  final Map<String, List<FeedItemModel>> otherCategories;

  const HomeFeedLoaded({
    this.searchQuery = '',
    required this.recentlyViewed,
    required this.popularProducts,
    required this.knownCategories,
    required this.otherCategories,
  });

  HomeFeedLoaded copyWith({
    String? searchQuery,
    List<FeedItemModel>? recentlyViewed,
    List<FeedItemModel>? popularProducts,
    Map<String, List<FeedItemModel>>? knownCategories,
    Map<String, List<FeedItemModel>>? otherCategories,
  }) {
    return HomeFeedLoaded(
      searchQuery: searchQuery ?? this.searchQuery,
      recentlyViewed: recentlyViewed ?? this.recentlyViewed,
      popularProducts: popularProducts ?? this.popularProducts,
      knownCategories: knownCategories ?? this.knownCategories,
      otherCategories: otherCategories ?? this.otherCategories,
    );
  }

  @override
  List<Object?> get props => [
    searchQuery,
    recentlyViewed,
    popularProducts,
    knownCategories,
    otherCategories,
  ];
}

class HomeFeedError extends HomeFeedState {
  final String message;

  const HomeFeedError(this.message);

  @override
  List<Object?> get props => [message];
}
