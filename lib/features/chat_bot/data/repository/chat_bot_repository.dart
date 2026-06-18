import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/data/network/network_api_services.dart';
import 'package:cell_it/features/chat_bot/data/models/chat_bot_message_model.dart';

class ChatBotRepository {
  final NetworkApiServices _apiServices = NetworkApiServices();

  Future<List<ChatBotMessageModel>> fetchChatHistory() async {
    final token = TokenManager.instance.getToken() ?? '';
    final response = await _apiServices.getApiAuthorized(
      ApiUrl.chatBotHistory,
      token,
    );

    if (response['success'] == true && response['data'] != null) {
      final List<dynamic> data = response['data'];
      // The API returns messages ordered. We can reverse if needed or just return.
      return data.map((json) => ChatBotMessageModel.fromJson(json)).toList();
    }
    return [];
  }

  Future<String> askQuestion(String message) async {
    final token = TokenManager.instance.getToken() ?? '';
    final response = await _apiServices.postApiAuthorizedWithBody(
      ApiUrl.chatBotAsk,
      token,
      {'message': message},
    );

    if (response['success'] == true && response['data'] != null) {
      return response['data']['reply'] ?? '';
    }
    return '';
  }
}
