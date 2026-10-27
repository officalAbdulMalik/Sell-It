import 'package:cell_it/core/localization/app_locale.dart';
import 'package:cell_it/data/exception/app_exceptions.dart';

class AuthErrorMapper {
  /// Maps various authentication error strings or exceptions to user-friendly messages.
  static String mapError(dynamic error) {
    final tr = AppLocale.tr;
    String message = '';

    if (error is AppException) {
      // If it's our custom exception, extract the raw message without prefix
      // We will look for common backend strings in this raw message
      message = error.toString();
    } else {
      message = error.toString().toLowerCase();
    }

    final lowerMessage = message.toLowerCase();
    bool has(List<String> needles) =>
        needles.any((n) => lowerMessage.contains(n.toLowerCase()));

    // ─── Network/Connection Errors ──────────────────────────────────────────
    // App-side network messages are created in the active language, so match
    // both the English and the translated text.

    if (has(['no internet connection', tr.noInternetConnection])) {
      return tr.authNoInternet;
    }
    if (has(['network request timed out', 'timeout', tr.requestTimedOut])) {
      return tr.authTimedOut;
    }

    // ─── Authentication Specific Errors ──────────────────────────────────────

    // Invalid Credentials
    if (has([
      'invalid credentials',
      'incorrect email or password',
      'invalid email or password',
      'unauthorized',
      tr.unauthorized,
    ])) {
      return tr.authInvalidCredentials;
    }

    // User Not Found
    if (has(['user not found', 'account not found'])) {
      return tr.authAccountNotFound;
    }

    // Registration Errors
    if (has([
      'email already exists',
      'user already exists',
      'already registered',
    ])) {
      return tr.authEmailAlreadyRegistered;
    }

    if (has(['invalid password', 'password must be'])) {
      return tr.authPasswordFormat;
    }

    if (has(['invalid email'])) {
      return tr.enterValidEmail;
    }

    // ─── General Fallback ────────────────────────────────────────────────────

    // If it was an AppException with a prefix, try to strip the prefix
    // (see app_exceptions.dart), in English or the active language.
    final prefixes = [
      'Invalid Request:',
      'Unauthorized Request:',
      'Error During Communication:',
      'No Internet Connection:',
      'Invalid Input:',
      '${tr.invalidRequest}:',
      '${tr.unauthorizedRequest}:',
      '${tr.errorDuringCommunication}:',
      '${tr.noInternetConnection}:',
      '${tr.invalidInput}:',
    ];

    String cleanedMessage = message;
    for (final prefix in prefixes) {
      if (cleanedMessage.startsWith(prefix)) {
        cleanedMessage = cleanedMessage.replaceFirst(prefix, '').trim();
        break;
      }
    }

    // Return the cleaned message if it's not empty, otherwise a generic one
    if (cleanedMessage.isNotEmpty && cleanedMessage.length < 100) {
      return cleanedMessage;
    }

    return tr.authFailedGeneric;
  }
}
