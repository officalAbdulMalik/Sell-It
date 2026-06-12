import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/data/network/network_api_services.dart';
import 'package:cell_it/features/my_ads/data/models/my_ads_response_model.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';

class MyAdsRepository {
  final NetworkApiServices _apiServices = NetworkApiServices();

  Future<MyAdsResponseModel> fetchMyAds() async {
    final token = TokenManager.instance.getToken() ?? '';
    
    final response = await _apiServices.getApiAuthorized(
      '${ApiUrl.baseUrl}/marketplace/my-ads',
      token,
    );

    return MyAdsResponseModel.fromJson(response);
  }

  Future<MyAdDetailResponseModel> fetchAdDetail(String id) async {
    final token = TokenManager.instance.getToken() ?? '';
    
    final response = await _apiServices.getApiAuthorized(
      '${ApiUrl.baseUrl}/marketplace/my-ads/$id',
      token,
    );

    return MyAdDetailResponseModel.fromJson(response);
  }
}
