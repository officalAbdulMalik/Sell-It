import 'package:cell_it/features/favorites/presentation/bloc/favorite_event.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteBloc extends Bloc<FavoriteEvent, FavoriteState> {
  static const String _favoritesKey = 'user_favorites_list';

  FavoriteBloc() : super(const FavoriteState()) {
    on<LoadFavorites>(_onLoadFavorites);
    on<ToggleFavorite>(_onToggleFavorite);
  }

  Future<void> _onLoadFavorites(
    LoadFavorites event,
    Emitter<FavoriteState> emit,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String> savedList = prefs.getStringList(_favoritesKey) ?? [];
      emit(state.copyWith(favoriteIds: savedList.toSet()));
    } catch (_) {
      // Ignored for now
    }
  }

  Future<void> _onToggleFavorite(
    ToggleFavorite event,
    Emitter<FavoriteState> emit,
  ) async {
    final currentFavorites = Set<String>.from(state.favoriteIds);

    if (currentFavorites.contains(event.itemId)) {
      currentFavorites.remove(event.itemId);
    } else {
      currentFavorites.add(event.itemId);
    }

    // Emit new state immediately for responsive UI
    emit(state.copyWith(favoriteIds: currentFavorites));

    // Persist in background
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_favoritesKey, currentFavorites.toList());
    } catch (_) {
      // Ignored
    }
  }
}
