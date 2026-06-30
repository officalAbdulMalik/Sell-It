import 'dart:convert';
import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/data/network/base_api_services.dart';
import 'package:cell_it/features/auth/data/models/login_model.dart';
import 'package:cell_it/features/auth/data/models/forgot_password_model.dart';
import 'package:cell_it/features/auth/data/models/verify_email_model.dart';
import 'package:cell_it/features/auth/data/models/signup_response_model.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';

class LoginRepository {
  final BaseApiService apiService;
  LoginRepository({required this.apiService});

  Future<LoginResponseModel> login({required Map<String, String> data}) async {
    try {
      final dynamic response = await apiService.postApiWithBody(
        ApiUrl.login,
        data,
      );
      final LoginResponseModel model = LoginResponseModel.fromJson(response);
      if (model.success == true) {
        await TokenManager.instance.saveToken(model.token!);
        await SharedPref.instance.saveToken(model.token!);
        await SharedPref.instance.saveIsLogin(true);
        await SharedPref.instance.saveHasSeenOnboarding(true);
        if (model.user != null) {
          await SharedPref.instance.saveUser(jsonEncode(model.user!.toJson()));
        }
      }
      return model;
    } catch (e) {
      print("LoginRepository: ${e.toString()}");
      return LoginResponseModel(message: e.toString());
    }
  }

  Future<SignupResponseModel> register({
    required Map<String, String> data,
  }) async {
    try {
      final dynamic response = await apiService.postApi(ApiUrl.register, data);
      final SignupResponseModel model = SignupResponseModel.fromJson(response);
      return model;
    } catch (e) {
      return SignupResponseModel(success: false, message: e.toString());
    }
  }

  Future<ForgotPasswordResponseModel> forgotPassword({
    required Map<String, String> data,
  }) async {
    try {
      final dynamic response = await apiService.postApiWithBody(
        ApiUrl.forgotPassword,
        data,
      );
      return ForgotPasswordResponseModel.fromJson(response);
    } catch (e) {
      return ForgotPasswordResponseModel(success: false, message: e.toString());
    }
  }

  Future<VerifyEmailResponseModel> verifyEmail({
    required Map<String, String> data,
  }) async {
    try {
      final dynamic response = await apiService.postApi(
        ApiUrl.verifyEmail,
        data,
      );
      final model = VerifyEmailResponseModel.fromJson(response);
      if (model.success == true && model.token != null) {
        await TokenManager.instance.saveToken(model.token!);
        await SharedPref.instance.saveIsLogin(true);
        await SharedPref.instance.saveHasSeenOnboarding(true);
      }
      return model;
    } catch (e) {
      return VerifyEmailResponseModel(success: false, message: e.toString());
    }
  }

  Future<ForgotPasswordResponseModel> resetPassword({
    required Map<String, String> data,
  }) async {
    try {
      final dynamic response = await apiService.postApiWithBody(
        ApiUrl.resetPassword,
        data,
      );
      return ForgotPasswordResponseModel.fromJson(response);
    } catch (e) {
      return ForgotPasswordResponseModel(success: false, message: e.toString());
    }
  }

  Future<LoginResponseModel> socialLogin({
    required Map<String, String> socialData,
    required String authProvider,
  }) async {
    try {
      final Map<String, dynamic> data = {
        'idToken': socialData['idToken'],
        'firebaseUID': socialData['uid'],
        'authProvider': authProvider,
        'email': socialData['email'],
        'fullname': socialData['fullname'],
        'fullName': socialData['fullname'], // Added for compatibility
        'name': socialData['fullname'], // Added for compatibility
        'profileImage': socialData['profileImage'],
        'image': socialData['profileImage'], // Added for compatibility
      };
      print("social login payload: $data");

      final dynamic response = await apiService.postApiWithBody(
        ApiUrl.socialLogin,
        data,
      );
      print("response of social login: $response");
      final LoginResponseModel model = LoginResponseModel.fromJson(response);
      if (model.success == true) {
        await TokenManager.instance.saveToken(model.token!);
        await SharedPref.instance.saveToken(model.token!);
        await SharedPref.instance.saveIsLogin(true);
        await SharedPref.instance.saveHasSeenOnboarding(true);
      }
      return model;
    } catch (e) {
      print("LoginRepository SocialLogin Error: ${e.toString()}");
      return LoginResponseModel(success: false, message: e.toString());
    }
  }

  Future<LoginResponseModel> deleteAccount() async {
    try {
      final token = SharedPref.instance.getToken();
      final dynamic response = await apiService.deleteApiAuthorized(
        ApiUrl.deleteAccount,
        token ?? '',
      );
      return LoginResponseModel.fromJson(response);
    } catch (e) {
      return LoginResponseModel(success: false, message: e.toString());
    }
  }
}
