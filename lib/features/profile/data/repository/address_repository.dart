import 'dart:convert';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/data/network/network_api_services.dart';
import 'package:cell_it/features/profile/data/models/address_model.dart';
import 'package:http/http.dart' as http;

class AddressRepository {
  final NetworkApiServices _apiServices = NetworkApiServices();

  Future<List<AddressModel>> getAddresses({String? query}) async {
    final token = TokenManager.instance.getToken() ?? '';
    final url = query != null && query.isNotEmpty
        ? '${ApiUrl.getAddresses}?search=$query'
        : ApiUrl.getAddresses;
    final response = await _apiServices.getApiAuthorized(
      url,
      token,
    );

    if (response != null && response['success'] == true) {
      final List data = response['data'] ?? [];
      return data
          .map((e) => AddressModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<AddressModel> createAddress(AddressModel address) async {
    final token = TokenManager.instance.getToken() ?? '';
    final response = await _apiServices.postApiAuthorized(
      ApiUrl.createAddress,
      token,
      data: address.toJson(),
    );

    if (response != null &&
        response['success'] == true &&
        response['data'] != null) {
      return AddressModel.fromJson(response['data'] as Map<String, dynamic>);
    } else {
      throw Exception(response?['message'] ?? 'Failed to create address');
    }
  }

  Future<AddressModel> updateAddress(AddressModel address) async {
    final token = TokenManager.instance.getToken() ?? '';

    // We might not have PATCH in NetworkApiServices, so use http directly if needed,
    // or assume putApiAuthorized / postApiAuthorized handles it. Wait, the prompt says "PATCH".
    // Let's use http directly to be safe, like other places in the app.
    final requestUrl = Uri.parse(ApiUrl.updateAddress(address.id));
    final httpResponse = await http.patch(
      requestUrl,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(address.toJson()),
    );

    final jsonMap = jsonDecode(httpResponse.body);
    if (httpResponse.statusCode >= 200 &&
        httpResponse.statusCode < 300 &&
        jsonMap['success'] == true) {
      return AddressModel.fromJson(jsonMap['data'] as Map<String, dynamic>);
    } else {
      throw Exception(jsonMap['message'] ?? 'Failed to update address');
    }
  }

  Future<bool> deleteAddress(String id) async {
    final token = TokenManager.instance.getToken() ?? '';

    // Using http directly for DELETE just in case.
    final requestUrl = Uri.parse(ApiUrl.deleteAddress(id));
    final httpResponse = await http.delete(
      requestUrl,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    final jsonMap = jsonDecode(httpResponse.body);
    if (httpResponse.statusCode >= 200 &&
        httpResponse.statusCode < 300 &&
        jsonMap['success'] == true) {
      return true;
    } else {
      throw Exception(jsonMap['message'] ?? 'Failed to delete address');
    }
  }
}
