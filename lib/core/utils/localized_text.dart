/// Picks a display string out of a listing-schema locale map like
/// `{"en": "...", "ur": "...", "ru": "..."}`. Falls back to the first
/// non-empty value when [locale] isn't present, and passes a plain string
/// straight through so callers don't need to check the shape themselves.
String localizedText(dynamic field, {String locale = 'en'}) {
  if (field is Map) {
    final map = Map<String, dynamic>.from(field);
    final value = map[locale]?.toString();
    if (value != null && value.isNotEmpty) return value;
    for (final v in map.values) {
      final s = v?.toString();
      if (s != null && s.isNotEmpty) return s;
    }
    return '';
  }
  return field?.toString() ?? '';
}
