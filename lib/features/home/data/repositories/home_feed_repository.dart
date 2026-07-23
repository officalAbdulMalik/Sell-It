import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/data/network/network_api_services.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';

class HomeFeedRepository {
  final _api = NetworkApiServices();

  Future<HomeFeedResponse> getFeed({String? searchQuery, String? city}) async {
    final token = TokenManager.instance.getToken();
    String url = ApiUrl.getMarketplaceFeed;
    List<String> queryParams = [];
    if (searchQuery != null && searchQuery.isNotEmpty) {
      queryParams.add('search=${Uri.encodeComponent(searchQuery)}');
    }
    if (city != null && city.isNotEmpty) {
      queryParams.add('city=${Uri.encodeComponent(city)}');
    }
    if (queryParams.isNotEmpty) {
      url += '?${queryParams.join('&')}';
    }
    final response = await _api.getApiOptionalAuth(
      url,
      token,
    );
    return HomeFeedResponse.fromJson(response as Map<String, dynamic>);
  }
}

