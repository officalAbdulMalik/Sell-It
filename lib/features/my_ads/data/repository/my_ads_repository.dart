import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/data/network/network_api_services.dart';
import 'package:cell_it/features/my_ads/data/models/my_ads_response_model.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class MyAdsRepository {
  final NetworkApiServices _apiServices = NetworkApiServices();

  Future<MyAdsResponseModel> fetchMyAds() async {
    final token = TokenManager.instance.getToken() ?? '';

    final response = await _apiServices.getApiAuthorized(
      '${ApiUrl.baseUrl}/marketplace/my-ads',
      token,
    );

    if (response is Map && response['ads'] is List) {
      final ads = response['ads'] as List;
      log('=== MY_ADS_LIST === ${ads.length} ad(s)');
      for (final raw in ads) {
        if (raw is! Map) continue;
        final id = raw['_id'] ?? raw['id'] ?? raw['adId'];
        final adId = raw['adId'];
        final mediaJson = raw['media'];
        final mediaThumbnail = mediaJson is Map ? mediaJson['thumbnail'] : null;
        log(
          '=== MY_ADS_LIST_ITEM === id: $id, adId: $adId, '
          'thumbnail: ${raw['thumbnail']}, media.thumbnail: $mediaThumbnail',
        );
      }
    }

    return MyAdsResponseModel.fromJson(response);
  }

  Future<MyAdDetailResponseModel> fetchAdDetail(String id) async {
    final token = TokenManager.instance.getToken() ?? '';

    final response = await _apiServices.getApiAuthorized(
      '${ApiUrl.baseUrl}/marketplace/my-ads/$id',
      token,
    );
    log(
      "response of specific ------------------------->${response.toString()}",
    );

    // Targeted, short — the full response dump above gets cut off by
    // logcat before reaching this field. Compares directly against
    // MY_ADS_LIST_ITEM's media.thumbnail for the same ad, since MyAdCard
    // (list) and EditAdScreen (this, detail) read from different endpoints
    // that may not return the same thing for the same ad.
    if (response is Map) {
      final dataJson = response['data'] is Map ? response['data'] : response;
      final mediaJson = dataJson is Map ? dataJson['media'] : null;
      log(
        '=== EDIT_AD_DETAIL_THUMBNAIL === thumbnail: ${dataJson is Map ? dataJson['thumbnail'] : null}, '
        'media.thumbnail: ${mediaJson is Map ? mediaJson['thumbnail'] : null}',
      );
    }

    return MyAdDetailResponseModel.fromJson(response);
  }

  /// Same endpoint and verb the create-ad flow's publish step uses —
  /// `PATCH /listing/:adId` — so edits land in the unified listing schema
  /// instead of the legacy `/marketplace/edit-ad/:adId`.
  Future<dynamic> editAd(String adId, Map<String, dynamic> data) async {
    final token = TokenManager.instance.getToken() ?? '';

    final response = await _apiServices.patchApiAuthorizedWithBody(
      ApiUrl.getListing(adId),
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

  Future<dynamic> withdrawAd(String adId) async {
    final token = TokenManager.instance.getToken() ?? '';
    final response = await _apiServices.patchApiAuthorized(
      '${ApiUrl.baseUrl}/marketplace/my-ads/$adId/withdraw',
      token,
    );
    return response;
  }

  Future<dynamic> resubmitAd(String adId) async {
    final token = TokenManager.instance.getToken() ?? '';
    final response = await _apiServices.patchApiAuthorized(
      '${ApiUrl.baseUrl}/marketplace/my-ads/$adId/resubmit',
      token,
    );
    return response;
  }

  Future<dynamic> duplicateAd(String adId) async {
    final token = TokenManager.instance.getToken() ?? '';
    final response = await _apiServices.postApiAuthorized(
      ApiUrl.duplicateAd(adId),
      token,
    );
    return response;
  }

  /// Fetches an existing ad and maps it to [AnalyzeVideoResponseModel]
  /// so it can be opened in ReviewDetailsScreen as a duplicate (new ad).
  Future<AnalyzeVideoResponseModel> fetchAdForDuplicate(String adId) async {
    final detail = await fetchAdDetail(adId);
    final d = detail.data;

    if (d == null) throw Exception(AppLocale.tr.adNotFound);

    final ai = d.aiAnalysis;

    return AnalyzeVideoResponseModel(
      // Passing the existing adId so the backend can duplicate it via the update-assessment endpoint
      assessmentId: adId,
      suggestedTitle: ai.suggestedTitle,
      brand: ai.brand,
      model: ai.model,
      detectedCondition: ai.detectedCondition,
      estimatedMarketPrice: ai.estimatedMarketPrice,
      category: ai.category,
      description: ai.description,
      year: ai.year,
      processor: ai.processor,
      memory: ai.memory,
      storage: ai.storage,
      additionalFields: (d.additionalFields).map((e) {
        final map = e as Map<String, dynamic>? ?? {};
        return AnalyzeVideoAdditionalField(
          label: map['label']?.toString() ?? '',
          value: map['value']?.toString() ?? '',
        );
      }).toList(),
      extractedImages: d.extractedImages,
      status: 'draft',
      createdAt: '',
      updatedAt: '',
    );
  }
}
