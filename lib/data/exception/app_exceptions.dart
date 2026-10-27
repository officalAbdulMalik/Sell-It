import 'package:cell_it/core/localization/app_locale.dart';

/// Base class for all custom application exceptions.
class AppException implements Exception {
  final String? _message;
  final String? _prefix;

  AppException([this._message, this._prefix]);

  @override
  String toString() {
    return '${_prefix != null ? "$_prefix: " : ""}${_message ?? ""}';
  }
}

/// Thrown when a network/communication error occurs (e.g. timeout, server error).
class FetchDataException extends AppException {
  FetchDataException([String? message])
    : super(message, AppLocale.tr.errorDuringCommunication);
}

/// Thrown when the server returns 400 Bad Request.
class BadRequestException extends AppException {
  BadRequestException([String? message])
    : super(message, AppLocale.tr.invalidRequest);
}

/// Thrown when the server returns 401 or 403 Unauthorized/Forbidden.
class UnauthorizedException extends AppException {
  UnauthorizedException([String? message])
    : super(message, AppLocale.tr.unauthorizedRequest);
}

// Keep old name as alias for backward compatibility
typedef UnauthorisedException = UnauthorizedException;

/// Thrown when there is no internet connection.
class NoInternetException extends AppException {
  NoInternetException([String? message])
    : super(message, AppLocale.tr.noInternetConnection);
}

/// Thrown when the user provides invalid input.
class InvalidInputException extends AppException {
  InvalidInputException([String? message])
    : super(message, AppLocale.tr.invalidInput);
}
