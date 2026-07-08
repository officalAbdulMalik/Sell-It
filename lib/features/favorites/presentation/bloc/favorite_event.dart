import 'package:equatable/equatable.dart';

abstract class FavoriteEvent extends Equatable {
  const FavoriteEvent();

  @override
  List<Object?> get props => [];
}

class LoadFavorites extends FavoriteEvent {
  final String? query;
  
  const LoadFavorites({this.query});

  @override
  List<Object?> get props => [query];
}

class ToggleFavorite extends FavoriteEvent {
  final String itemId;

  const ToggleFavorite(this.itemId);

  @override
  List<Object?> get props => [itemId];
}

class ClearFavorites extends FavoriteEvent {}
