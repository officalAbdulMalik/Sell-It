import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/core/widgets/dialogs/auth_required_dialog.dart';
import 'package:flutter/material.dart';

/// A utility that guards actions behind authentication.
///
/// Usage:
/// ```dart
/// AuthGate.check(context, () {
///   // your authenticated action here
/// });
/// ```
class AuthGate {
  AuthGate._();

  /// Checks if the user is authenticated.
  /// - If YES → runs [action] immediately.
  /// - If NO  → shows the [AuthRequiredDialog] bottom sheet.
  static void check(BuildContext context, VoidCallback action) {
    if (TokenManager.instance.hasToken()) {
      action();
    } else {
      showAuthRequiredDialog(context);
    }
  }
}
