import 'package:equatable/equatable.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';

enum FavoriteStatus { initial, loading, success, error }

class FavoriteState extends Equatable {
  final Set<String> favoriteIds;
  final FavoriteStatus status;
  final List<FeedItemModel> favorites;
  final String? errorMessage;

  const FavoriteState({
    this.favoriteIds = const {},
    this.status = FavoriteStatus.initial,
    this.favorites = const [],
    this.errorMessage,
  });

  bool isFavorite(String id) => favoriteIds.contains(id);

  FavoriteState copyWith({
    Set<String>? favoriteIds,
    FavoriteStatus? status,
    List<FeedItemModel>? favorites,
    String? errorMessage,
  }) {
    return FavoriteState(
      favoriteIds: favoriteIds ?? this.favoriteIds,
      status: status ?? this.status,
      favorites: favorites ?? this.favorites,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [favoriteIds, status, favorites, errorMessage];
}
