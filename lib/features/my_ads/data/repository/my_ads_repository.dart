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

  Future<dynamic> editAd(String adId, Map<String, dynamic> data) async {
    final token = TokenManager.instance.getToken() ?? '';

    final response = await _apiServices.putApiAuthorizedWithBody(
      ApiUrl.editAd(adId),
      token,
      data,
    );

    return response;
  }

  Future<dynamic> markAdSold(String adId) async {
    final token = TokenManager.instance.getToken() ?? '';
    final response = await _apiServices.patchApiAuthorized(
      '${ApiUrl.baseUrl}/marketplace/my-ads/$adId/mark-sold',
      token,
    );
    return response;
  }

  Future<dynamic> pauseAd(String adId) async {
    final token = TokenManager.instance.getToken() ?? '';
    final response = await _apiServices.patchApiAuthorized(
      '${ApiUrl.baseUrl}/marketplace/my-ads/$adId/pause',
      token,
    );
    return response;
  }

  Future<dynamic> reactivateAd(String adId) async {
    final token = TokenManager.instance.getToken() ?? '';
    final response = await _apiServices.patchApiAuthorized(
      '${ApiUrl.baseUrl}/marketplace/my-ads/$adId/reactivate',
      token,
    );
    return response;
  }

  Future<dynamic> deleteAd(String adId) async {
    final token = TokenManager.instance.getToken() ?? '';
    final response = await _apiServices.deleteApiAuthorized(
      '${ApiUrl.baseUrl}/marketplace/my-ads/$adId',
      token,
    );
    return response;
  }
}
