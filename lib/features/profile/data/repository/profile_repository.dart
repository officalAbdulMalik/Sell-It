import 'dart:io';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/data/network/network_api_services.dart';
import 'package:cell_it/features/profile/data/models/profile_model.dart';
import 'package:cell_it/features/profile/data/models/public_profile_model.dart';

class ProfileRepository {
  final NetworkApiServices _apiServices = NetworkApiServices();

  Future<ProfileResponseModel> fetchUserProfile() async {
    final token = TokenManager.instance.getToken() ?? '';

    final response = await _apiServices.getApiAuthorized(
      ApiUrl.getUserProfile,
      token,
    );

    return ProfileResponseModel.fromJson(response);
  }

  Future<PublicProfileResponseModel> fetchPublicProfile(
    String id, {
    int page = 1,
  }) async {
    final token = TokenManager.instance.getToken() ?? '';

    final response = await _apiServices.getApiAuthorized(
      ApiUrl.getPublicProfile(id, page: page),
      token,
    );

    return PublicProfileResponseModel.fromJson(response);
  }

  Future<dynamic> updateUserProfile(Map<String, dynamic> data) async {
    final token = TokenManager.instance.getToken() ?? '';

    final response = await _apiServices.putApiAuthorizedWithBody(
      ApiUrl.updateUserInfo,
      token,
      data,
    );

    return response;
  }

  Future<dynamic> changePassword(String oldPassword, String newPassword) async {
    final token = TokenManager.instance.getToken() ?? '';

    final response = await _apiServices.patchApiAuthorizedWithBody(
      ApiUrl.changePassword,
      token,
      {
        'oldPassword': oldPassword,
        'newPassword': newPassword,
      },
    );

    return response;
  }

  Future<dynamic> deleteAccount() async {
    final token = TokenManager.instance.getToken() ?? '';

    final response = await _apiServices.deleteApiAuthorized(
      ApiUrl.deleteAccount,
      token,
    );

    return response;
  }

  Future<dynamic> submitAppReview(int rating, String message) async {
    final token = TokenManager.instance.getToken() ?? '';
    final response = await _apiServices.postApiAuthorizedWithBody(
      ApiUrl.postAppReview,
      token,
      {
        'rating': rating,
        'feedback': message,
        'platform': Platform.isIOS ? 'iOS' : 'Android',
      },
    );
    return response;
  }
}
