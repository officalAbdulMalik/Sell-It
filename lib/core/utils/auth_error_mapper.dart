import 'package:cell_it/data/exception/app_exceptions.dart';

class AuthErrorMapper {
  /// Maps various authentication error strings or exceptions to user-friendly messages.
  static String mapError(dynamic error) {
    String message = '';

    if (error is AppException) {
      // If it's our custom exception, extract the raw message without prefix
      // We will look for common backend strings in this raw message
      message = error.toString();
    } else {
      message = error.toString().toLowerCase();
    }

    final lowerMessage = message.toLowerCase();

    // ─── Network/Connection Errors ──────────────────────────────────────────

    if (lowerMessage.contains('no internet connection')) {
      return "No internet connection. Please check your network.";
    }
    if (lowerMessage.contains('network request timed out') ||
        lowerMessage.contains('timeout')) {
      return "Connection timed out. Please try again.";
    }

    // ─── Authentication Specific Errors ──────────────────────────────────────

    // Invalid Credentials
    if (lowerMessage.contains('invalid credentials') ||
        lowerMessage.contains('incorrect email or password') ||
        lowerMessage.contains('invalid email or password') ||
        lowerMessage.contains('unauthorized')) {
      return "Invalid email or password. Please try again.";
    }

    // User Not Found
    if (lowerMessage.contains('user not found') ||
        lowerMessage.contains('account not found')) {
      return "No account found with this email.";
    }

    // Registration Errors
    if (lowerMessage.contains('email already exists') ||
        lowerMessage.contains('user already exists') ||
        lowerMessage.contains('already registered')) {
      return "This email is already registered. Please login instead.";
    }

    if (lowerMessage.contains('invalid password') ||
        lowerMessage.contains('password must be')) {
      return "The password format is incorrect or too short.";
    }

    if (lowerMessage.contains('invalid email')) {
      return "Please enter a valid email address.";
    }

    // ─── General Fallback ────────────────────────────────────────────────────

    // If it was an AppException with a prefix, try to strip the prefix
    // Prefix lookup from app_exceptions.dart: "Invalid Request:", "Unauthorized Request:", "Error During Communication:"
    final prefixes = [
      'Invalid Request:',
      'Unauthorized Request:',
      'Error During Communication:',
      'No Internet Connection:',
      'Invalid Input:'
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

    return "Authentication failed. Please try again later.";
  }
}
