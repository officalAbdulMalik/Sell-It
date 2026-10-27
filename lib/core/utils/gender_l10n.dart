import 'package:cell_it/core/localization/app_locale.dart';
import 'package:cell_it/l10n/app_localizations.dart';

/// Gender is saved to the API in English ("Male", "Female",
/// "Prefer not to say") but shown in the active language.
class GenderL10n {
  static const List<String> values = ['Male', 'Female', 'Prefer not to say'];

  static String label(AppLocalizations l10n, String value) {
    switch (value) {
      case 'Male':
        return l10n.genderMale;
      case 'Female':
        return l10n.genderFemale;
      case 'Prefer not to say':
        return l10n.genderPreferNotToSay;
      default:
        return value;
    }
  }

  /// The API value for text shown in a field, in any supported language.
  static String toValue(String text) {
    for (final locale in AppLocale.supported) {
      final l10n = lookupAppLocalizations(locale);
      for (final value in values) {
        if (label(l10n, value) == text) return value;
      }
    }
    return text;
  }
}
