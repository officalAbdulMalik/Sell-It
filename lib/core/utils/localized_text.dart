import 'package:cell_it/core/localization/app_locale.dart';

/// Picks a display string out of a listing-schema locale map like
/// `{"en": "...", "ur": "...", "ru": "..."}`. Uses the app's active language
/// unless [locale] is given, then English, then the first non-empty value,
/// and passes a plain string straight through so callers don't need to check
/// the shape themselves.
String localizedText(dynamic field, {String? locale}) {
  if (field is Map) {
    final map = Map<String, dynamic>.from(field);
    for (final code in [locale ?? AppLocale.languageCode, 'en']) {
      final value = map[code]?.toString();
      if (value != null && value.isNotEmpty) return value;
    }
    for (final v in map.values) {
      final s = v?.toString();
      if (s != null && s.isNotEmpty) return s;
    }
    return '';
  }
  return field?.toString() ?? '';
}
