import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/data/network/network_api_services.dart';

class ReportRepository {
  final NetworkApiServices _apiServices = NetworkApiServices();

  /// POST /actions/report — authorized.
  Future<void> reportUser({
    required String reportedUserId,
    required String reason,
    String? comment,
  }) async {
    final token = TokenManager.instance.getToken() ?? '';

    final body = <String, dynamic>{
      'reportedUserId': reportedUserId,
      'reason': reason,
      if (comment != null && comment.isNotEmpty) 'comment': comment,
    };

    final response = await _apiServices.postApiAuthorizedWithBody(
      ApiUrl.reportUser,
      token,
      body,
    );

    if (response['success'] != true) {
      throw Exception(
        response['msg'] ?? response['message'] ?? 'Failed to submit report',
      );
    }
  }
}
