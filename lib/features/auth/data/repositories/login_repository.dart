import 'dart:convert';
import 'dart:developer';
import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/data/network/base_api_services.dart';
import 'package:cell_it/features/auth/data/models/login_model.dart';
import 'package:cell_it/features/auth/data/models/forgot_password_model.dart';
import 'package:cell_it/features/auth/data/models/verify_email_model.dart';
import 'package:cell_it/features/auth/data/models/signup_response_model.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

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
        await _sendFcmToken();
      }
      return model;
    } catch (e) {
      log("LoginRepository: ${e.toString()}");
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
        await _sendFcmToken();
      }
      return model;
    } catch (e) {
      return VerifyEmailResponseModel(success: false, message: e.toString());
    }
  }

  Future<ForgotPasswordResponseModel> verifyResetOtp({
    required Map<String, String> data,
  }) async {
    try {
      final dynamic response = await apiService.postApiWithBody(
        ApiUrl.verifyResetOtp,
        data,
      );
      return ForgotPasswordResponseModel.fromJson(response);
    } catch (e) {
      return ForgotPasswordResponseModel(success: false, message: e.toString());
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
      log("social login payload: $data");

      final dynamic response = await apiService.postApiWithBody(
        ApiUrl.socialLogin,
        data,
      );
      log("response of social login: $response");
      final LoginResponseModel model = LoginResponseModel.fromJson(response);
      if (model.success == true) {
        await TokenManager.instance.saveToken(model.token!);
        await SharedPref.instance.saveToken(model.token!);
        await SharedPref.instance.saveIsLogin(true);
        await SharedPref.instance.saveHasSeenOnboarding(true);
        if (model.user != null) {
          await SharedPref.instance.saveUser(jsonEncode(model.user!.toJson()));
        }
        await _sendFcmToken();
      }
      return model;
    } catch (e) {
      log("LoginRepository SocialLogin Error: ${e.toString()}");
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

  Future<void> _sendFcmToken() async {
    try {
      final String? token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        log("FCM Token: $token");
        final data = {"token": token};
        final dynamic response = await apiService.postApiAuthorizedWithBody(
          ApiUrl.userFcmToken,
          SharedPref.instance.getToken() ?? '',
          data,
        );
        log("FCM token saved successfully response: $response");
      }
    } catch (e) {
      log("Error sending FCM token: $e");
    }
  }
}
