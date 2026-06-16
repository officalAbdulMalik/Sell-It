import 'package:equatable/equatable.dart';

class FavoriteState extends Equatable {
  final Set<String> favoriteIds;

  const FavoriteState({this.favoriteIds = const {}});

  bool isFavorite(String id) => favoriteIds.contains(id);

  FavoriteState copyWith({
    Set<String>? favoriteIds,
  }) {
    return FavoriteState(
      favoriteIds: favoriteIds ?? this.favoriteIds,
    );
  }

  @override
  List<Object?> get props => [favoriteIds];
}
