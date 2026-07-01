import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/data/network/network_api_services.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';

class FavoriteRepository {
  final NetworkApiServices _apiServices = NetworkApiServices();

  Future<List<FeedItemModel>> getFavorites({String? query}) async {
    final token = TokenManager.instance.getToken() ?? '';
    final url = query != null && query.isNotEmpty
        ? '${ApiUrl.getFavorites}?search=$query'
        : ApiUrl.getFavorites;
    final response = await _apiServices.getApiAuthorized(
      url,
      token,
    );

    if (response != null && response['success'] == true) {
      final List data = response['favorites'] ?? response['data'] ?? [];

      return data.map((e) {
        if (e is Map<String, dynamic> &&
            e.containsKey('adId') &&
            e['adId'] is Map) {
          final adData = e['adId'] as Map<String, dynamic>;
          return FeedItemModel.fromJson(adData);
        }
        return FeedItemModel.fromJson(e as Map<String, dynamic>);
      }).toList();
    } else if (response != null && response is List) {
      return response
          .map((e) => FeedItemModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return [];
  }

  Future<dynamic> toggleFavorite(String adId) async {
    final token = TokenManager.instance.getToken() ?? '';
    final response = await _apiServices.postApiAuthorized(
      ApiUrl.toggleFavorite(adId),
      token,
    );
    return response;
  }
}
