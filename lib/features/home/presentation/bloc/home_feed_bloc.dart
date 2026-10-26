import 'dart:async';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/home/data/repositories/home_feed_repository.dart';
import 'package:cell_it/features/home/presentation/bloc/home_feed_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/core/services/location_service.dart';
import 'package:cell_it/core/utils/category_mapping.dart';
import 'package:cell_it/core/utils/socket_payload.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─────────────────────────────────────────────────────────────────────────────

class HomeFeedBloc extends Bloc<HomeFeedEvent, HomeFeedState> {
  final HomeFeedRepository _repository;
  int _fetchCounter = 0;
  io.Socket? _socket;
  String? _socketToken;

  HomeFeedBloc({HomeFeedRepository? repository})
    : _repository = repository ?? HomeFeedRepository(),
      super(const HomeFeedInitial()) {
    on<HomeFeedFetchRequested>(_onFetchRequested);
    on<HomeFeedAdMetricsUpdated>(_onAdMetricsUpdated);
    _ensureSocket();
  }

  /// (Re)connects the socket when the auth token has changed since it was
  /// opened, e.g. after logging in from the bottom sheet while Home stays alive.
  void _ensureSocket() {
    final token = TokenManager.instance.getToken() ?? '';
    if (_socket != null && token == _socketToken) return;

    _socket?.dispose();
    _socketToken = token;
    _socket = io.io(ApiUrl.chatSocketUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
      'forceNew': true,
      'extraHeaders': {'Authorization': 'Bearer $token'},
    });

    _socket?.onConnect((_) {
      print('HOME SOCKET: Connected successfully');
    });

    _socket?.on('ad_metrics_updated', (data) {
      final map = socketPayloadAsMap(data);
      final adId = map?['adId']?.toString();
      if (map == null || adId == null) return;
      // Metrics may be nested under 'metrics' or sent as flat fields.
      add(HomeFeedAdMetricsUpdated(adId, socketPayloadAsMap(map['metrics']) ?? map));
    });

    _socket?.connect();
  }

  void _onAdMetricsUpdated(
    HomeFeedAdMetricsUpdated event,
    Emitter<HomeFeedState> emit,
  ) {
    if (state is HomeFeedLoaded) {
      final currentState = state as HomeFeedLoaded;

      FeedItemModel updateItem(FeedItemModel item) {
        if (item.id == event.adId) {
          return item.copyWith(
            engagementScore:
                (event.metrics['engagementScore'] as num?)?.toInt() ??
                item.engagementScore,
            clickCount:
                (event.metrics['clickCount'] as num?)?.toInt() ??
                item.clickCount,
            shareCount:
                (event.metrics['shareCount'] as num?)?.toInt() ??
                item.shareCount,
            chatCount:
                (event.metrics['chatCount'] as num?)?.toInt() ?? item.chatCount,
          );
        }
        return item;
      }

      final recentlyViewed = currentState.recentlyViewed
          .map(updateItem)
          .toList();
      final popularProducts = currentState.popularProducts
          .map(updateItem)
          .toList();

      final knownCategories = <String, List<FeedItemModel>>{};
      currentState.knownCategories.forEach((key, list) {
        knownCategories[key] = list.map(updateItem).toList();
      });

      final otherCategories = <String, List<FeedItemModel>>{};
      currentState.otherCategories.forEach((key, list) {
        otherCategories[key] = list.map(updateItem).toList();
      });

      emit(
        currentState.copyWith(
          recentlyViewed: recentlyViewed,
          popularProducts: popularProducts,
          knownCategories: knownCategories,
          otherCategories: otherCategories,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _socket?.disconnect();
    _socket?.dispose();
    return super.close();
  }

  Future<void> _onFetchRequested(
    HomeFeedFetchRequested event,
    Emitter<HomeFeedState> emit,
  ) async {
    final currentFetchId = ++_fetchCounter;
    _ensureSocket();
    // On refresh keep the current feed on screen instead of the skeleton.
    if (state is! HomeFeedLoaded) emit(const HomeFeedLoading());
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedLoc = prefs.getString('cached_user_location');
      String? cityFilter;
      if (cachedLoc != null &&
          cachedLoc != 'All Locations' &&
          !cachedLoc.contains('Location') &&
          !cachedLoc.contains('Disabled') &&
          !cachedLoc.contains('Denied')) {
        cityFilter = cachedLoc.split(',').first.trim();
      }

      final feed = await _repository.getFeed(
        searchQuery: event.searchQuery,
        city: cityFilter,
      );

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

        final knownLabel = CategoryMapping.resolveKnownCategory(cat);
        if (knownLabel != null) {
          knownCategories.putIfAbsent(knownLabel, () => []).add(item);
        } else {
          otherCategories.putIfAbsent(cat, () => []).add(item);
        }
      }

      // Re-order knownCategories to match the fixed category row order.
      final orderedKnown = <String, List<FeedItemModel>>{};
      for (final label in CategoryMapping.mapping.keys) {
        if (knownCategories.containsKey(label)) {
          orderedKnown[label] = knownCategories[label]!;
        }
      }

      emit(
        HomeFeedLoaded(
          searchQuery: event.searchQuery ?? '',
          recentlyViewed: feed.recentlyViewed,
          popularProducts: feed.popularProducts,
          knownCategories: orderedKnown,
          otherCategories: otherCategories,
        ),
      );
    } catch (e) {
      if (currentFetchId == _fetchCounter) emit(HomeFeedError(e.toString()));
    } finally {
      event.completer?.complete();
    }
  }
}
