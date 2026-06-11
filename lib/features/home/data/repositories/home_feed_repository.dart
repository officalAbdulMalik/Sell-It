import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/data/network/network_api_services.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';

class HomeFeedRepository {
  final _api = NetworkApiServices();

  Future<HomeFeedResponse> getFeed() async {
    final token = TokenManager.instance.getToken() ?? '';
    final response = await _api.getApiAuthorized(
      ApiUrl.getMarketplaceFeed,
      token,
    );
    return HomeFeedResponse.fromJson(response as Map<String, dynamic>);
  }
}

