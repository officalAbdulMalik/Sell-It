import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/data/network/network_api_services.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';

class HomeFeedRepository {
  final _api = NetworkApiServices();

  Future<HomeFeedResponse> getFeed({String? searchQuery}) async {
    final token = TokenManager.instance.getToken() ?? '';
    String url = ApiUrl.getMarketplaceFeed;
    if (searchQuery != null && searchQuery.isNotEmpty) {
      url += '?search=${Uri.encodeComponent(searchQuery)}';
    }
    final response = await _api.getApiAuthorized(
      url,
      token,
    );
    return HomeFeedResponse.fromJson(response as Map<String, dynamic>);
  }
}

