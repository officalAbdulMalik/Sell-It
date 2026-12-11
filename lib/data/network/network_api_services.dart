import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/localization/app_locale.dart';
import 'package:cell_it/data/exception/app_exceptions.dart';
import 'package:cell_it/data/network/base_api_services.dart';

class NetworkApiServices implements BaseApiService {
  // ─── Shared Headers ────────────────────────────────────────────────────────

  Map<String, String> _jsonHeaders() => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'Accept-Language': AppLocale.languageCode,
  };

  Map<String, String> _authorizedHeaders(String token) => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'Accept-Language': AppLocale.languageCode,
    'Authorization': 'Bearer $token',
  };

  // ─── GET ───────────────────────────────────────────────────────────────────

  /// GET, no authentication. Optional custom [headers].
  @override
  Future<dynamic> getApi(String url, {Map<String, String>? headers}) async {
    if (kDebugMode) print('[GET] $url');
    try {
      final response = await http
          .get(Uri.parse(url), headers: headers ?? _jsonHeaders())
          .timeout(const Duration(seconds: 20));
      if (kDebugMode) print('[RESPONSE] ${response.body}');
      return _convertResponse(response);
    } on SocketException {
      throw NoInternetException(AppLocale.tr.noInternetConnection);
    } on TimeoutException {
      throw FetchDataException(AppLocale.tr.requestTimedOut);
    }
  }

  /// GET with Bearer [token] authorization.
  @override
  Future<dynamic> getApiAuthorized(String url, String token) async {
    if (kDebugMode) print('[GET AUTH] $url');
    try {
      final response = await http
          .get(Uri.parse(url), headers: _authorizedHeaders(token))
          .timeout(const Duration(seconds: 20));
      if (kDebugMode) print('[RESPONSE] ${response.body}');
      return _convertResponse(response, token: token);
    } on SocketException {
      throw NoInternetException(AppLocale.tr.noInternetConnection);
    } on TimeoutException {
      throw FetchDataException(AppLocale.tr.requestTimedOut);
    }
  }

  /// GET with optional Bearer [token]. Sends auth header only when token is non-empty.
  /// Allows guest users to browse public endpoints without a token.
  @override
  Future<dynamic> getApiOptionalAuth(String url, String? token) async {
    if (kDebugMode) print('[GET OPTIONAL AUTH] $url');
    final hasToken = token != null && token.isNotEmpty;
    final headers = hasToken ? _authorizedHeaders(token) : _jsonHeaders();
    try {
      final response = await http
          .get(Uri.parse(url), headers: headers)
          .timeout(const Duration(seconds: 20));
      if (kDebugMode) print('[RESPONSE] ${response.body}');
      return _convertResponse(response, token: token);
    } on SocketException {
      throw NoInternetException(AppLocale.tr.noInternetConnection);
    } on TimeoutException {
      throw FetchDataException(AppLocale.tr.requestTimedOut);
    }
  }

  // ─── POST ──────────────────────────────────────────────────────────────────

  /// POST, no authentication. [data] sent as form-encoded body (or use [headers] override).
  @override
  Future<dynamic> postApi(
    String url,
    dynamic data, {
    Map<String, String>? headers,
  }) async {
    if (kDebugMode) print('[POST] $url');
    try {
      final response = await http
          .post(Uri.parse(url), body: data, headers: headers)
          .timeout(const Duration(seconds: 10));
      if (kDebugMode) print('[RESPONSE] ${response.body}');
      return _convertResponse(response);
    } on SocketException {
      throw NoInternetException(AppLocale.tr.noInternetConnection);
    } on TimeoutException {
      throw FetchDataException(AppLocale.tr.requestTimedOut);
    }
  }

  /// POST, no authentication. [body] is JSON-encoded automatically.
  @override
  Future<dynamic> postApiWithBody(String url, Map<String, dynamic> body) async {
    if (kDebugMode) print('[POST JSON] $url | body: $body');
    try {
      final response = await http
          .post(Uri.parse(url), body: jsonEncode(body), headers: _jsonHeaders())
          .timeout(const Duration(seconds: 10));
      if (kDebugMode) print('[RESPONSE] ${response.body}');
      return _convertResponse(response);
    } on SocketException {
      throw NoInternetException(AppLocale.tr.noInternetConnection);
    } on TimeoutException {
      throw FetchDataException(AppLocale.tr.requestTimedOut);
    }
  }

  /// POST, with Bearer [token] authorization. Optional [data] is JSON-encoded.
  @override
  Future<dynamic> postApiAuthorized(
    String url,
    String token, {
    Map<String, dynamic>? data,
  }) async {
    if (kDebugMode) print('[POST AUTH] $url | data: $data');
    try {
      final response = await http
          .post(
            Uri.parse(url),
            body: data != null ? jsonEncode(data) : null,
            headers: _authorizedHeaders(token),
          )
          .timeout(const Duration(seconds: 10));
      if (kDebugMode) print('[RESPONSE] ${response.body}');
      return _convertResponse(response, token: token);
    } on SocketException {
      throw NoInternetException(AppLocale.tr.noInternetConnection);
    } on TimeoutException {
      throw FetchDataException(AppLocale.tr.requestTimedOut);
    }
  }

  /// POST, with Bearer [token] authorization. [body] is JSON-encoded.
  @override
  Future<dynamic> postApiAuthorizedWithBody(
    String url,
    String token,
    Map<String, dynamic> body,
  ) async {
    if (kDebugMode) print('[POST AUTH BODY] $url | body: $body');
    try {
      final response = await http
          .post(
            Uri.parse(url),
            body: jsonEncode(body),
            headers: _authorizedHeaders(token),
          )
          .timeout(const Duration(seconds: 10));
      if (kDebugMode) print('[RESPONSE] ${response.body}');
      return _convertResponse(response, token: token);
    } on SocketException {
      throw NoInternetException(AppLocale.tr.noInternetConnection);
    } on TimeoutException {
      throw FetchDataException(AppLocale.tr.requestTimedOut);
    }
  }

  // ─── PATCH ─────────────────────────────────────────────────────────────────

  /// PATCH, with Bearer [token] authorization. [body] is JSON-encoded.
  @override
  Future<dynamic> patchApiAuthorizedWithBody(
    String url,
    String token,
    Map<String, dynamic> body,
  ) async {
    if (kDebugMode) print('[PATCH AUTH BODY] $url | body: $body');
    try {
      final response = await http
          .patch(
            Uri.parse(url),
            body: jsonEncode(body),
            headers: _authorizedHeaders(token),
          )
          .timeout(const Duration(seconds: 10));
      if (kDebugMode) print('[RESPONSE] ${response.body}');
      return _convertResponse(response, token: token);
    } on SocketException {
      throw NoInternetException(AppLocale.tr.noInternetConnection);
    } on TimeoutException {
      throw FetchDataException(AppLocale.tr.requestTimedOut);
    }
  }

  @override
  Future<dynamic> putApiAuthorizedWithBody(
    String url,
    String token,
    Map<String, dynamic> body,
  ) async {
    if (kDebugMode) print('[PUT AUTH BODY] $url | body: $body');
    try {
      final response = await http
          .put(
            Uri.parse(url),
            body: jsonEncode(body),
            headers: _authorizedHeaders(token),
          )
          .timeout(const Duration(seconds: 10));

      if (kDebugMode) print('[RESPONSE] ${response.body}');
      return _convertResponse(response, token: token);
    } on SocketException {
      throw NoInternetException(AppLocale.tr.noInternetConnection);
    } on TimeoutException {
      throw FetchDataException(AppLocale.tr.requestTimedOut);
    }
  }

  @override
  Future<dynamic> patchApiAuthorized(
    String url,
    String token, {
    Map<String, dynamic>? data,
  }) async {
    if (kDebugMode) print('[PATCH AUTH] $url | data: $data');
    try {
      final response = await http
          .patch(
            Uri.parse(url),
            body: data != null ? jsonEncode(data) : null,
            headers: _authorizedHeaders(token),
          )
          .timeout(const Duration(seconds: 10));

      if (kDebugMode) print('[RESPONSE] ${response.body}');
      return _convertResponse(response, token: token);
    } on SocketException {
      throw NoInternetException(AppLocale.tr.noInternetConnection);
    } on TimeoutException {
      throw FetchDataException(AppLocale.tr.requestTimedOut);
    }
  }

  @override
  Future<dynamic> deleteApiAuthorized(String url, String token) async {
    if (kDebugMode) print('[DELETE AUTH] $url');
    try {
      final response = await http
          .delete(Uri.parse(url), headers: _authorizedHeaders(token))
          .timeout(const Duration(seconds: 10));

      if (kDebugMode) print('[RESPONSE] ${response.body}');
      return _convertResponse(response, token: token);
    } on SocketException {
      throw NoInternetException(AppLocale.tr.noInternetConnection);
    } on TimeoutException {
      throw FetchDataException(AppLocale.tr.requestTimedOut);
    }
  }

  // ─── Helper Methods ────────────────────────────────────────────────────────
  String _extractErrorMessage(
    Map<String, dynamic> responseJson,
    String defaultMsg,
  ) {
    // 1. Check for top-level 'msg'
    if (responseJson['msg'] != null) {
      return responseJson['msg'].toString();
    }

    // 2. Check for 'errors' object/list
    if (responseJson['errors'] != null) {
      final errors = responseJson['errors'];

      // Case A: 'errors' is a Map (like {"msg": ["Invalid email address"]})
      if (errors is Map) {
        if (errors['msg'] != null) {
          final msg = errors['msg'];
          if (msg is List && msg.isNotEmpty) {
            return msg[0].toString();
          }
          return msg.toString();
        }
        if (errors['message'] != null) {
          return errors['message'].toString();
        }
        // Fallback to string representation of the map if it's small
        if (errors.isNotEmpty && errors.toString().length < 100) {
          return errors.toString();
        }
      }

      // Case B: 'errors' is a List (legacy/standard approach)
      if (errors is List && errors.isNotEmpty) {
        final firstError = errors[0];
        if (firstError is String) {
          return firstError;
        }
        if (firstError is Map) {
          return firstError['msg']?.toString() ??
              firstError['message']?.toString() ??
              defaultMsg;
        }
        return firstError.toString();
      }
    }

    // 3. Fallback to top-level 'message' (standard for some frameworks)
    if (responseJson['message'] != null) {
      return responseJson['message'].toString();
    }

    return defaultMsg;
  }

  // ─── Response Converter ────────────────────────────────────────────────────

  /// Called when an authorized request is rejected with 401, i.e. the stored
  /// token expired or was revoked. Set once at startup (see main.dart).
  static void Function()? onSessionExpired;
  static String? _expiredToken;

  /// [token] is the bearer token the request was sent with, if any.
  dynamic _convertResponse(http.Response response, {String? token}) {
    final status = response.statusCode;
    if (kDebugMode) print('[STATUS] $status');

    final body = response.body.trim();
    dynamic json;
    if (body.isNotEmpty) {
      try {
        json = jsonDecode(body);
      } on FormatException {
        // Plain-text body (e.g. "Not authorized, token failed").
      }
    }

    if (status >= 200 && status < 300) {
      // An empty (204) or plain-text body on a 2xx is still a success.
      return json ?? {'success': true, if (body.isNotEmpty) 'msg': body};
    }

    final serverMessage = json is Map<String, dynamic>
        ? _extractErrorMessage(json, '')
        : body;
    String message(String fallback) =>
        serverMessage.isNotEmpty ? serverMessage : fallback;

    // A 401 from change-password means the *submitted* current password was
    // wrong, not that the stored token died. Treating it as an expired session
    // logged the user out instead of showing the field error (TC-ACC-50).
    // Login/signup can't reach here: they send no token.
    final requestedUrl = response.request?.url.toString() ?? '';
    final isPasswordCheck = requestedUrl.startsWith(ApiUrl.changePassword);

    if (status == 401 &&
        token != null &&
        token.isNotEmpty &&
        !isPasswordCheck) {
      // Fire once per token, even if several requests fail together.
      if (_expiredToken != token) {
        _expiredToken = token;
        onSessionExpired?.call();
      }
    }

    if (status == 401 || status == 403) {
      throw UnauthorizedException(message(AppLocale.tr.unauthorized));
    }
    if (status == 404) throw FetchDataException(message(AppLocale.tr.notFound));
    if (status >= 500)
      throw FetchDataException(AppLocale.tr.serverErrorCode(status));
    throw BadRequestException(
      message(
        status == 400
            ? AppLocale.tr.badRequest
            : AppLocale.tr.requestFailedCode(status),
      ),
    );
  }

  dynamic convertResponse(http.Response response) {
    try {
      final dynamic responseJson = jsonDecode(response.body);
      return responseJson;
    } on FormatException {
      // Server returned plain text (e.g. "Not authorized, token failed")
      // Wrap it in a standard map so BLoC can handle it gracefully
      return {'status': false, 'msg': response.body};
    }
  }

  @override
  Future<dynamic> putApi(
    String url,
    dynamic data, {
    Map<String, String>? headers,
  }) async {
    if (kDebugMode) print('[PUT] $url | data: $data');
    dynamic responseJson;
    try {
      final response = await http
          .put(
            Uri.parse(url),
            body: data != null ? jsonEncode(data) : null,
            headers: headers ?? _jsonHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (kDebugMode) print('[RESPONSE] ${response.body}');
      responseJson = _convertResponse(response);
    } on SocketException {
      throw NoInternetException(AppLocale.tr.noInternetConnection);
    } on TimeoutException {
      throw FetchDataException(AppLocale.tr.requestTimedOut);
    }

    return responseJson;
  }
}
