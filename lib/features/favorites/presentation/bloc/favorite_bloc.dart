import 'package:cell_it/features/favorites/presentation/bloc/favorite_event.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/favorites/data/repository/favorite_repository.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class FavoriteBloc extends Bloc<FavoriteEvent, FavoriteState> {
  final FavoriteRepository favoriteRepository;

  FavoriteBloc({required this.favoriteRepository})
    : super(const FavoriteState()) {
    on<LoadFavorites>(_onLoadFavorites);
    on<ToggleFavorite>(_onToggleFavorite);
    on<ClearFavorites>((event, emit) => emit(const FavoriteState()));
  }

  Future<void> _onLoadFavorites(
    LoadFavorites event,
    Emitter<FavoriteState> emit,
  ) async {
    print('====================================');
    print(
      'FAVORITE API: Calling GET /favorites${event.query != null && event.query!.isNotEmpty ? '?search=${event.query}' : ''}',
    );
    print('====================================');
    emit(state.copyWith(status: FavoriteStatus.loading));
    try {
      final favoritesList = await favoriteRepository.getFavorites(
        query: event.query,
      );
      final savedIds = favoritesList.map((e) => e.id).toSet();
      emit(
        state.copyWith(
          status: FavoriteStatus.success,
          favorites: favoritesList,
          favoriteIds: savedIds,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: FavoriteStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onToggleFavorite(
    ToggleFavorite event,
    Emitter<FavoriteState> emit,
  ) async {
    final currentFavorites = Set<String>.from(state.favoriteIds);
    final currentList = List<FeedItemModel>.from(state.favorites);

    if (currentFavorites.contains(event.itemId)) {
      currentFavorites.remove(event.itemId);
      currentList.removeWhere((item) => item.id == event.itemId);
    } else {
      currentFavorites.add(event.itemId);

      // Optimistically insert item into list
      if (event.optimisticItem != null &&
          !currentList.any((item) => item.id == event.itemId)) {
        final feedItem = _convertToFeedItemModel(
          event.itemId,
          event.optimisticItem,
        );
        if (feedItem != null) {
          currentList.insert(0, feedItem);
        }
      }
    }

    // Emit new state immediately for responsive UI
    emit(state.copyWith(favoriteIds: currentFavorites, favorites: currentList));

    print('====================================');
    print('FAVORITE API: Calling POST /favorites/${event.itemId}');
    print('====================================');

    // Persist to API in background
    try {
      await favoriteRepository.toggleFavorite(event.itemId);
      print('FAVORITE API: Toggle success!');
    } catch (e) {
      print('FAVORITE API: Toggle failed - $e');
    }
  }

  FeedItemModel? _convertToFeedItemModel(String id, dynamic data) {
    if (data == null) return null;

    if (data is FeedItemModel) {
      return data;
    }

    if (data is HomeProductData) {
      return FeedItemModel(
        id: id,
        aiAnalysis: AiAnalysis(
          suggestedTitle: data.title,
          brand: '',
          model: '',
          detectedCondition: '',
          estimatedMarketPrice:
              double.tryParse(data.price.replaceAll(RegExp(r'[^0-9.]'), '')) ??
              0,
          category: data.tag,
          description: '',
        ),
        user: FeedItemUser(
          id: data.sellerId,
          name: AppLocale.tr.unknown,
          email: '',
        ),
        extractedImages: data.imageUrl.isNotEmpty ? [data.imageUrl] : [],
        videoUrl: data.videoUrl,
        status: 'active',
        clickCount: 0,
        shareCount: 0,
        chatCount: 0,
        engagementScore: 0,
        createdAt: DateTime.now().toIso8601String(),
        city: data.location,
        address: data.address,
      );
    }

    return null;
  }
}
