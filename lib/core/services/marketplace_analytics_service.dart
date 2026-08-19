import 'dart:convert';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class MarketplaceAnalyticsService {
  static final MarketplaceAnalyticsService _instance =
      MarketplaceAnalyticsService._internal();
  factory MarketplaceAnalyticsService() => _instance;
  MarketplaceAnalyticsService._internal();

  Future<void> trackInteraction(String adId, String interactionType) async {
    try {
      final token = await TokenManager.instance.getToken() ?? '';
      if (token.isEmpty) return;

      final payload = {"adId": adId, "interactionType": interactionType};

      final response = await http.post(
        Uri.parse(ApiUrl.trackMarketplaceInteraction),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(payload),
      );

      if (kDebugMode) {
        print(
          '[ANALYTICS] tracked $interactionType for ad $adId: ${response.statusCode}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('[ANALYTICS] tracking failed: $e');
      }
    }
  }
}
