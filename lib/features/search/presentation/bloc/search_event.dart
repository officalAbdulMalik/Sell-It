import 'package:equatable/equatable.dart';

abstract class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object?> get props => [];
}

class SearchQueryChanged extends SearchEvent {
  final String query;

  const SearchQueryChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class SearchSubmitted extends SearchEvent {
  final String query;

  const SearchSubmitted(this.query);

  @override
  List<Object?> get props => [query];
}

class SearchSortChanged extends SearchEvent {
  final String sortOption;

  const SearchSortChanged(this.sortOption);

  @override
  List<Object?> get props => [sortOption];
}

class SearchFilterApplied extends SearchEvent {
  // Pass filter parameters as needed. For now, empty or basic map.
  final Map<String, dynamic> filters;

  const SearchFilterApplied(this.filters);

  @override
  List<Object?> get props => [filters];
}

class SearchFiltersReset extends SearchEvent {
  const SearchFiltersReset();
}

class SearchClearRecent extends SearchEvent {
  const SearchClearRecent();
}

class LoadRecentSearches extends SearchEvent {
  const LoadRecentSearches();
}

class DeleteRecentSearch extends SearchEvent {
  final String id;
  const DeleteRecentSearch(this.id);

  @override
  List<Object?> get props => [id];
}

class LoadMoreSearchResults extends SearchEvent {
  const LoadMoreSearchResults();
}
