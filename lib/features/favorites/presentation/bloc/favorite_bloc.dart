import 'package:cell_it/features/favorites/presentation/bloc/favorite_event.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/favorites/data/repository/favorite_repository.dart';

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
    print('FAVORITE API: Calling GET /favorites${event.query != null && event.query!.isNotEmpty ? '?search=${event.query}' : ''}');
    print('====================================');
    emit(state.copyWith(status: FavoriteStatus.loading));
    try {
      final favoritesList = await favoriteRepository.getFavorites(query: event.query);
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

    if (currentFavorites.contains(event.itemId)) {
      currentFavorites.remove(event.itemId);
    } else {
      currentFavorites.add(event.itemId);
    }

    // Emit new state immediately for responsive UI
    emit(state.copyWith(favoriteIds: currentFavorites));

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
}
