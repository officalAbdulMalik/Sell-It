import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cell_it/features/search/presentation/bloc/search_event.dart';
import 'package:cell_it/features/search/presentation/bloc/search_state.dart';
import 'package:cell_it/features/search/data/repository/search_repository.dart';
import 'package:cell_it/features/search/data/models/recent_search_model.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final SearchRepository repository;

  List<RecentSearchModel> _recentSearches = [];

  String _currentQuery = '';
  String _currentSort = 'newest';
  Map<String, dynamic> _currentFilters = {};

  int _currentPage = 1;
  int _totalPages = 1;

  bool _isSubmitted = false;
  int _searchSessionId = 0;

  int get activeFiltersCount => _currentFilters.keys
      .where(
        (k) =>
            k != 'category' &&
            _currentFilters[k] != null &&
            _currentFilters[k].toString().isNotEmpty,
      )
      .length;

  SearchBloc({required this.repository})
    : super(const SearchInitial(recentSearches: [])) {
    on<LoadRecentSearches>(_onLoadRecentSearches);
    on<SearchQueryChanged>(_onQueryChanged);
    on<SearchSubmitted>(_onSubmitted);
    on<SearchSortChanged>(_onSortChanged);
    on<SearchFilterApplied>(_onFilterApplied);
    on<SearchFiltersReset>(_onFiltersReset);
    on<SearchClearRecent>(_onClearRecent);
    on<DeleteRecentSearch>(_onDeleteRecentSearch);
    on<LoadMoreSearchResults>(_onLoadMore);

    add(const LoadRecentSearches());
  }

  Future<void> _onLoadRecentSearches(
    LoadRecentSearches event,
    Emitter<SearchState> emit,
  ) async {
    _recentSearches = await repository.getRecentSearches();
    if ((state is SearchInitial || _currentQuery.isEmpty) &&
        _currentFilters.isEmpty) {
      emit(SearchInitial(recentSearches: _recentSearches));
    }
  }

  Future<void> _onQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    final trimmed = event.query.trim();
    if (trimmed == _currentQuery.trim() && _isSubmitted) {
      return;
    }

    _isSubmitted = false;
    _currentQuery = event.query;
    _searchSessionId++;
    final currentSession = _searchSessionId;

    if (_currentQuery.isEmpty) {
      if (_currentFilters.isNotEmpty) {
        _currentPage = 1;
        emit(SearchLoading());
        await _fetchResults(emit);
      } else {
        emit(SearchInitial(recentSearches: _recentSearches));
      }
      return;
    }

    final suggestions = await repository.getSearchSuggestions(_currentQuery);
    if (currentSession != _searchSessionId || _isSubmitted) {
      return;
    }

    emit(
      SearchSuggestionsLoaded(suggestions: suggestions, query: _currentQuery),
    );
  }

  Future<void> _onSubmitted(
    SearchSubmitted event,
    Emitter<SearchState> emit,
  ) async {
    _isSubmitted = true;
    _searchSessionId++;
    _currentQuery = event.query;

    if (_currentQuery.isEmpty && _currentFilters.isEmpty) {
      emit(SearchInitial(recentSearches: _recentSearches));
      return;
    }

    // Save the recent search query to the server in background without blocking UI
    repository
        .saveRecentSearch(_currentQuery)
        .then((_) async {
          _recentSearches = await repository.getRecentSearches();
        })
        .catchError((_) {});

    _currentPage = 1;
    emit(SearchLoading());
    await _fetchResults(emit);
  }

  Future<void> _onSortChanged(
    SearchSortChanged event,
    Emitter<SearchState> emit,
  ) async {
    _isSubmitted = true;
    _searchSessionId++;

    if (event.sortOption == 'nearest' &&
        (_currentFilters['lat'] == null || _currentFilters['lng'] == null)) {
      emit(SearchLoading());
      try {
        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          emit(SearchError(AppLocale.tr.locationServicesDisabledSort));
          return;
        }
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
          if (permission == LocationPermission.denied) {
            emit(SearchError(AppLocale.tr.locationPermsDeniedSort));
            return;
          }
        }
        if (permission == LocationPermission.deniedForever) {
          emit(SearchError(AppLocale.tr.locationPermsPermDeniedSort));
          return;
        }
        Position position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
          ),
        );
        _currentFilters = Map.from(_currentFilters);
        _currentFilters['lat'] = position.latitude;
        _currentFilters['lng'] = position.longitude;
      } catch (e) {
        emit(SearchError(AppLocale.tr.failedToGetLocation('$e')));
        return;
      }
    }

    _currentSort = event.sortOption;
    _currentPage = 1;
    emit(SearchLoading());
    await _fetchResults(emit);
  }

  Future<void> _onFilterApplied(
    SearchFilterApplied event,
    Emitter<SearchState> emit,
  ) async {
    _isSubmitted = true;
    _searchSessionId++;
    _currentFilters = event.filters;
    _currentPage = 1;
    emit(SearchLoading());
    await _fetchResults(emit);
  }

  Future<void> _onFiltersReset(
    SearchFiltersReset event,
    Emitter<SearchState> emit,
  ) async {
    _isSubmitted = true;
    _searchSessionId++;
    _currentFilters = {};
    _currentPage = 1;
    emit(SearchLoading());
    await _fetchResults(emit);
  }

  Future<void> _onLoadMore(
    LoadMoreSearchResults event,
    Emitter<SearchState> emit,
  ) async {
    if (state is SearchLoaded) {
      final currentState = state as SearchLoaded;
      if (currentState.hasReachedMax) return;

      _currentPage++;

      try {
        final response = await repository.fetchSearchResults(
          query: _currentQuery,
          category: _currentFilters['category'] as String?,
          minPrice: _currentFilters['minPrice'] as int?,
          maxPrice: _currentFilters['maxPrice'] as int?,
          condition: _currentFilters['condition'] as String?,
          postedWithin: _currentFilters['postedWithin'] as String?,
          lat: _currentFilters['lat'] as double?,
          lng: _currentFilters['lng'] as double?,
          radius: _currentFilters['radius'] as int?,
          sortBy: _currentSort,
          page: _currentPage,
        );

        if (response.success) {
          _totalPages = response.totalPages;

          if (response.ads.isEmpty) {
            emit(currentState.copyWith(hasReachedMax: true));
          } else {
            emit(
              SearchLoaded(
                results: List.of(currentState.results)..addAll(response.ads),
                query: _currentQuery,
                sortOption: _currentSort,
                filters: _currentFilters,
                currentPage: _currentPage,
                totalPages: _totalPages,
                totalResults: response.total,
                hasReachedMax: _currentPage >= _totalPages,
              ),
            );
          }
        }
      } catch (e) {
        emit(SearchError(e.toString()));
      }
    }
  }

  Future<void> _onClearRecent(
    SearchClearRecent event,
    Emitter<SearchState> emit,
  ) async {
    final success = await repository.clearAllRecentSearches();
    if (success) {
      _recentSearches = [];
      if (state is SearchInitial) {
        emit(SearchInitial(recentSearches: _recentSearches));
      }
    }
  }

  Future<void> _onDeleteRecentSearch(
    DeleteRecentSearch event,
    Emitter<SearchState> emit,
  ) async {
    final success = await repository.deleteRecentSearch(event.id);
    if (success) {
      _recentSearches = List.from(_recentSearches)
        ..removeWhere((item) => item.id == event.id);
      if (state is SearchInitial) {
        emit(SearchInitial(recentSearches: _recentSearches));
      }
    }
  }

  Future<void> _fetchResults(Emitter<SearchState> emit) async {
    try {
      final response = await repository.fetchSearchResults(
        query: _currentQuery,
        category: _currentFilters['category'] as String?,
        minPrice: _currentFilters['minPrice'] as int?,
        maxPrice: _currentFilters['maxPrice'] as int?,
        condition: _currentFilters['condition'] as String?,
        postedWithin: _currentFilters['postedWithin'] as String?,
        lat: _currentFilters['lat'] as double?,
        lng: _currentFilters['lng'] as double?,
        radius: _currentFilters['radius'] as int?,
        sortBy: _currentSort,
        page: _currentPage,
      );

      if (response.success) {
        _totalPages = response.totalPages;

        if (response.ads.isEmpty) {
          emit(SearchEmpty(query: _currentQuery));
        } else {
          emit(
            SearchLoaded(
              results: response.ads,
              query: _currentQuery,
              sortOption: _currentSort,
              filters: _currentFilters,
              currentPage: _currentPage,
              totalPages: _totalPages,
              totalResults: response.total,
              hasReachedMax: _currentPage >= _totalPages,
            ),
          );
        }
      } else {
        emit(SearchError(AppLocale.tr.failedToLoadSearchResults));
      }
    } catch (e) {
      emit(SearchError(e.toString()));
    }
  }
}
