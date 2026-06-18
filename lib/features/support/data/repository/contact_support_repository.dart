import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/data/network/network_api_services.dart';

class ContactSupportRepository {
  final NetworkApiServices _apiServices = NetworkApiServices();

  /// POST /support/contact — sends a support ticket.
  ///
  /// [subject] and [message] are required. [attachmentUrl] is optional.
  Future<void> submitSupportRequest({
    required String subject,
    required String message,
    String? attachmentUrl,
  }) async {
    final token = TokenManager.instance.getToken() ?? '';

    final body = <String, dynamic>{
      'subject': subject,
      'message': message,
      if (attachmentUrl != null && attachmentUrl.isNotEmpty)
        'attachmentUrl': attachmentUrl,
    };

    final response = await _apiServices.postApiAuthorizedWithBody(
      ApiUrl.contactSupport,
      token,
      body,
    );

    // Treat any non-success response as an error
    if (response['success'] != true) {
      throw Exception(
        response['msg'] ?? response['message'] ?? 'Failed to send request',
      );
    }
  }
}
