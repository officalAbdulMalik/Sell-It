import 'dart:async';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/home/data/repositories/home_feed_repository.dart';
import 'package:cell_it/features/home/presentation/bloc/home_feed_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// ── Known categories in display order ────────────────────────────────────────
// Key   = display label shown on screen
// Value = list of API category strings (lower-case) that map to this label
const Map<String, List<String>> _categoryMapping = {
  'Phones': ['smartphone', 'phone', 'mobile phone', 'mobile phones', 'phones'],
  'Cars': ['car', 'cars', 'vehicle', 'vehicles', 'automobile'],
  'Buy Property': ['property', 'real estate', 'buy property'],
  'For Rent': ['rent', 'for rent', 'rental'],
  'Electronics': [
    'electronics',
    'electronic',
    'laptop',
    'laptops',
    'computer peripherals',
    'peripheral',
    'monitor',
    'cable',
    'office setup',
  ],
  'Bikes': ['bikes', 'bike', 'motorcycle', 'motorbike', 'bicycles'],
  'Business': ['business'],
  'Services': ['services', 'service'],
  'Pets': ['pets', 'pet'],
  'Furniture': ['furniture'],
  'Fashion': ['fashion', 'clothing', 'apparel'],
  'Sports': ['sports', 'sport'],
  'Kids': ['kids', 'kid', 'children', 'child'],
};

/// Returns the known display label for an API category string, or null.
String? _resolveKnownCategory(String apiCategory) {
  final lower = apiCategory.trim().toLowerCase();
  for (final entry in _categoryMapping.entries) {
    if (entry.value.contains(lower)) return entry.key;
  }
  return null;
}

// ─────────────────────────────────────────────────────────────────────────────

class HomeFeedBloc extends Bloc<HomeFeedEvent, HomeFeedState> {
  final HomeFeedRepository _repository;
  Timer? _debounce;
  String _currentQuery = '';
  int _fetchCounter = 0;

  HomeFeedBloc({HomeFeedRepository? repository})
      : _repository = repository ?? HomeFeedRepository(),
        super(const HomeFeedInitial()) {
    on<HomeFeedFetchRequested>(_onFetchRequested);
    on<HomeFeedSearchChanged>(_onSearchChanged);
  }

  void _onSearchChanged(
    HomeFeedSearchChanged event,
    Emitter<HomeFeedState> emit,
  ) {
    _currentQuery = event.query;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      add(HomeFeedFetchRequested(searchQuery: _currentQuery));
    });
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }

  Future<void> _onFetchRequested(
    HomeFeedFetchRequested event,
    Emitter<HomeFeedState> emit,
  ) async {
    final currentFetchId = ++_fetchCounter;
    emit(const HomeFeedLoading());
    try {
      final feed = await _repository.getFeed(searchQuery: event.searchQuery);

      if (currentFetchId != _fetchCounter) {
        // A newer fetch was requested; ignore this stale response.
        return;
      }

      // Deduplicate items by id across both lists.
      final allItems = <String, FeedItemModel>{};
      for (final item in [...feed.recentlyViewed, ...feed.popularProducts]) {
        allItems[item.id] = item;
      }

      // Separate into known and other category buckets.
      final knownCategories = <String, List<FeedItemModel>>{};
      final otherCategories = <String, List<FeedItemModel>>{};

      for (final item in allItems.values) {
        final cat = item.category.trim();
        if (cat.isEmpty) continue;

        final knownLabel = _resolveKnownCategory(cat);
        if (knownLabel != null) {
          knownCategories.putIfAbsent(knownLabel, () => []).add(item);
        } else {
          otherCategories.putIfAbsent(cat, () => []).add(item);
        }
      }

      // Re-order knownCategories to match the fixed category row order.
      final orderedKnown = <String, List<FeedItemModel>>{};
      for (final label in _categoryMapping.keys) {
        if (knownCategories.containsKey(label)) {
          orderedKnown[label] = knownCategories[label]!;
        }
      }

      emit(HomeFeedLoaded(
        searchQuery: event.searchQuery ?? '',
        recentlyViewed: feed.recentlyViewed,
        popularProducts: feed.popularProducts,
        knownCategories: orderedKnown,
        otherCategories: otherCategories,
      ));
    } catch (e) {
      emit(HomeFeedError(e.toString()));
    }
  }
}

