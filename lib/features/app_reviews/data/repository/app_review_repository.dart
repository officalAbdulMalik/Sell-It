import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/data/network/network_api_services.dart';
import 'package:cell_it/features/app_reviews/data/models/app_review_model.dart';

class AppReviewRepository {
  final NetworkApiServices _apiServices = NetworkApiServices();

  Future<AppReviewResponse> getAppReviews({int page = 1, int limit = 10}) async {
    final token = TokenManager.instance.getToken() ?? '';
    final response = await _apiServices.getApiAuthorized(
      '${ApiUrl.getAppReviews}?page=$page&limit=$limit',
      token,
    );
    return AppReviewResponse.fromJson(response);
  }

  Future<dynamic> postAppReview({
    required int rating,
    required String feedback,
    required String platform,
  }) async {
    final token = TokenManager.instance.getToken() ?? '';
    final data = {
      'rating': rating,
      'feedback': feedback,
      'platform': platform,
    };
    final response = await _apiServices.postApiAuthorizedWithBody(
      ApiUrl.postAppReview,
      token,
      data,
    );
    return response;
  }
}
