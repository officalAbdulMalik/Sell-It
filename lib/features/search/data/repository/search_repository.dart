import 'package:flutter/foundation.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/core/utils/category_mapping.dart';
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

    final String? backendCategory = category != null && category.isNotEmpty
        ? CategoryMapping.getBackendCategory(category)
        : null;

    // Build query parameters
    final Map<String, String> queryParams = {};
    if (query != null && query.isNotEmpty) queryParams['q'] = query;
    if (backendCategory != null && backendCategory.isNotEmpty) {
      queryParams['category'] = backendCategory;
    }
    if (minPrice != null) queryParams['minPrice'] = minPrice.toString();
    if (maxPrice != null) queryParams['maxPrice'] = maxPrice.toString();
    if (condition != null && condition.isNotEmpty) {
      queryParams['condition'] = condition;
    }
    if (postedWithin != null && postedWithin.isNotEmpty) {
      queryParams['postedWithin'] = postedWithin;
    }
    if (lat != null) queryParams['lat'] = lat.toString();
    if (lng != null) queryParams['lng'] = lng.toString();
    if (radius != null) queryParams['radius'] = radius.toString();
    if (sortBy != null && sortBy.isNotEmpty) queryParams['sortBy'] = sortBy;
    queryParams['page'] = page.toString();
    queryParams['limit'] = limit.toString();

    const String baseEndpoint = ApiUrl.search;
    final uri = Uri.parse(baseEndpoint).replace(queryParameters: queryParams);

    debugPrint('🌐 [SEARCH API REQUEST]');
    debugPrint('   URL: ${uri.toString()}');
    debugPrint('   UI Category: "$category" | Backend Category: "$backendCategory"');
    debugPrint('   Query: "$query" | Query Params: $queryParams');

    final response = await _api.getApiAuthorized(uri.toString(), token ?? '');

    debugPrint('📥 [SEARCH API RESPONSE RECEIVED]:');
    if (response is Map) {
      debugPrint('   Success: ${response['success']}');
      if (response.containsKey('ads')) {
        debugPrint('   ads count: ${(response['ads'] as List?)?.length ?? 0}');
      }
      if (response.containsKey('recentlyViewed')) {
        debugPrint('   recentlyViewed count: ${(response['recentlyViewed'] as List?)?.length ?? 0}');
      }
      if (response.containsKey('popularProducts')) {
        debugPrint('   popularProducts count: ${(response['popularProducts'] as List?)?.length ?? 0}');
      }
      debugPrint('   Response Data: $response');
    } else {
      debugPrint('   Raw Response: $response');
    }

    final model = SearchResponseModel.fromJson(response as Map<String, dynamic>);
    debugPrint('📦 [SEARCH MODEL PARSED]: Total items parsed = ${model.ads.length}');

    if (category != null && category.isNotEmpty && model.ads.isNotEmpty) {
      final filteredAds = model.ads
          .where((item) => CategoryMapping.matchesCategory(item.category, category))
          .toList();

      debugPrint('🎯 [CATEGORY FILTER]: Filtered from ${model.ads.length} to ${filteredAds.length} matching "$category"');
      for (final ad in filteredAds) {
        debugPrint(
          '     - Matched Ad: "${ad.aiAnalysis.suggestedTitle}" (category: "${ad.category}")',
        );
      }

      if (filteredAds.isNotEmpty) {
        return SearchResponseModel(
          success: model.success,
          total: filteredAds.length,
          page: model.page,
          totalPages: 1,
          ads: filteredAds,
        );
      }
    }

    return model;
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
