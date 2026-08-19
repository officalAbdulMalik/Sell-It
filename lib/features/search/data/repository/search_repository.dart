import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/data/network/network_api_services.dart';
import 'package:cell_it/features/search/data/models/search_response_model.dart';
import 'package:cell_it/features/search/data/models/recent_search_model.dart';
import 'package:cell_it/features/search/data/models/search_suggestion_model.dart';

class SearchRepository {
  final NetworkApiServices _api = NetworkApiServices();

  Future<SearchResponseModel> fetchSearchResults({
    String? query,
    String? category,
    int? minPrice,
    int? maxPrice,
    String? condition,
    String? postedWithin,
    double? lat,
    double? lng,
    int? radius,
    String? sortBy,
    int page = 1,
    int limit = 10,
  }) async {
    final token = TokenManager.instance.getToken();

    // Build query parameters
    final Map<String, String> queryParams = {};
    if (query != null && query.isNotEmpty) queryParams['q'] = query;
    if (category != null && category.isNotEmpty)
      queryParams['category'] = category;
    if (minPrice != null) queryParams['minPrice'] = minPrice.toString();
    if (maxPrice != null) queryParams['maxPrice'] = maxPrice.toString();
    if (condition != null && condition.isNotEmpty)
      queryParams['condition'] = condition;
    if (postedWithin != null && postedWithin.isNotEmpty)
      queryParams['postedWithin'] = postedWithin;
    if (lat != null) queryParams['lat'] = lat.toString();
    if (lng != null) queryParams['lng'] = lng.toString();
    if (radius != null) queryParams['radius'] = radius.toString();
    if (sortBy != null && sortBy.isNotEmpty) queryParams['sortBy'] = sortBy;
    queryParams['page'] = page.toString();
    queryParams['limit'] = limit.toString();

    // Use the marketplace/feed endpoint when filtering by category only (no text query)
    // because /search doesn't properly filter by category
    final String baseEndpoint =
        (category != null &&
            category.isNotEmpty &&
            (query == null || query.isEmpty))
        ? ApiUrl.getMarketplaceFeed
        : ApiUrl.search;

    final uri = Uri.parse(baseEndpoint).replace(queryParameters: queryParams);

    final response = await _api.getApiAuthorized(uri.toString(), token ?? '');

    return SearchResponseModel.fromJson(response as Map<String, dynamic>);
  }

  Future<List<RecentSearchModel>> getRecentSearches() async {
    try {
      final token = TokenManager.instance.getToken() ?? '';
      final response = await _api.getApiAuthorized(
        ApiUrl.recentSearches,
        token,
      );
      if (response != null &&
          response is Map<String, dynamic> &&
          response['success'] == true) {
        final data = response['data'] as List<dynamic>? ?? [];
        final parsedData = data
            .map(
              (e) => RecentSearchModel.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList();
        print('✅ Parsed ${parsedData.length} recent searches from API');
        return parsedData;
      }
      return [];
    } catch (e) {
      print('❌ Error in getRecentSearches: $e');
      return [];
    }
  }

  Future<bool> saveRecentSearch(String query) async {
    if (query.isEmpty) return false;
    try {
      final token = TokenManager.instance.getToken() ?? '';
      final response = await _api.postApiAuthorized(
        ApiUrl.recentSearches,
        token,
        data: {'query': query},
      );
      if (response != null &&
          response is Map<String, dynamic> &&
          response['success'] == true) {
        print('✅ Successfully saved recent search for: $query');
        return true;
      }
      print('❌ Failed to save recent search for: $query');
      return false;
    } catch (e) {
      print('❌ Error saving recent search: $e');
      return false;
    }
  }

  Future<List<SearchSuggestionModel>> getSearchSuggestions(String query) async {
    if (query.isEmpty) return [];
    try {
      final token = TokenManager.instance.getToken();
      final uri = Uri.parse(
        ApiUrl.searchSuggestions,
      ).replace(queryParameters: {'q': query});
      final response = await _api.getApiOptionalAuth(uri.toString(), token);
      if (response != null &&
          response is Map<String, dynamic> &&
          response['success'] == true) {
        final data = response['data'] as List<dynamic>? ?? [];
        return data
            .map(
              (e) => SearchSuggestionModel.fromJson(e as Map<String, dynamic>),
            )
            .toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<bool> deleteRecentSearch(String id) async {
    try {
      final token = TokenManager.instance.getToken() ?? '';
      final response = await _api.deleteApiAuthorized(
        ApiUrl.deleteRecentSearch(id),
        token,
      );
      if (response != null &&
          response is Map<String, dynamic> &&
          response['success'] == true) {
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> clearAllRecentSearches() async {
    try {
      final token = TokenManager.instance.getToken() ?? '';
      final response = await _api.deleteApiAuthorized(
        ApiUrl.clearRecentSearches,
        token,
      );
      if (response != null &&
          response is Map<String, dynamic> &&
          response['success'] == true) {
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
