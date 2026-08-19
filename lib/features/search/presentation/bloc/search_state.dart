import 'package:equatable/equatable.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/search/data/models/recent_search_model.dart';
import 'package:cell_it/features/search/data/models/search_suggestion_model.dart';

abstract class SearchState extends Equatable {
  const SearchState();

  @override
  List<Object?> get props => [];
}

class SearchInitial extends SearchState {
  final List<RecentSearchModel> recentSearches;

  const SearchInitial({this.recentSearches = const []});

  @override
  List<Object?> get props => [recentSearches];
}

class SearchLoading extends SearchState {}

class SearchSuggestionsLoaded extends SearchState {
  final List<SearchSuggestionModel> suggestions;
  final String query;

  const SearchSuggestionsLoaded({
    required this.suggestions,
    required this.query,
  });

  @override
  List<Object?> get props => [suggestions, query];
}

class SearchLoaded extends SearchState {
  final List<FeedItemModel> results;
  final String query;
  final String sortOption;
  final Map<String, dynamic> filters;
  final int currentPage;
  final int totalPages;
  final int totalResults;
  final bool hasReachedMax;

  const SearchLoaded({
    required this.results,
    required this.query,
    required this.sortOption,
    required this.filters,
    this.currentPage = 1,
    this.totalPages = 1,
    this.totalResults = 0,
    this.hasReachedMax = false,
  });

  SearchLoaded copyWith({
    List<FeedItemModel>? results,
    String? query,
    String? sortOption,
    Map<String, dynamic>? filters,
    int? currentPage,
    int? totalPages,
    int? totalResults,
    bool? hasReachedMax,
  }) {
    return SearchLoaded(
      results: results ?? this.results,
      query: query ?? this.query,
      sortOption: sortOption ?? this.sortOption,
      filters: filters ?? this.filters,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalResults: totalResults ?? this.totalResults,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }

  @override
  List<Object?> get props => [
    results,
    query,
    sortOption,
    filters,
    currentPage,
    totalPages,
    totalResults,
    hasReachedMax,
  ];
}

class SearchEmpty extends SearchState {
  final String query;

  const SearchEmpty({required this.query});

  @override
  List<Object?> get props => [query];
}

class SearchError extends SearchState {
  final String message;

  const SearchError(this.message);

  @override
  List<Object?> get props => [message];
}
