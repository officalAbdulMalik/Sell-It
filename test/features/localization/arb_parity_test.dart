import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the translation files: every English text has an Urdu one with the
/// same placeholders, so no screen falls back to a missing translation.
void main() {
  Map<String, dynamic> load(String path) =>
      jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

  final en = load('lib/l10n/app_en.arb');
  final ur = load('lib/l10n/app_ur.arb');
  Iterable<String> messageKeys(Map<String, dynamic> m) =>
      m.keys.where((k) => !k.startsWith('@'));
  Set<String> placeholders(String text) =>
      RegExp(r'\{(\w+)\}').allMatches(text).map((m) => m.group(1)!).toSet();

  test('English and Urdu have exactly the same keys', () {
    final enKeys = messageKeys(en).toSet();
    final urKeys = messageKeys(ur).toSet();
    expect(enKeys.difference(urKeys), isEmpty, reason: 'missing in Urdu');
    expect(urKeys.difference(enKeys), isEmpty, reason: 'missing in English');
  });

  test('every Urdu text is filled in and keeps its placeholders', () {
    for (final key in messageKeys(en)) {
      final enText = en[key] as String;
      final urText = ur[key] as String;
      expect(urText.trim(), isNotEmpty, reason: key);
      expect(placeholders(urText), placeholders(enText), reason: key);
    }
  });

  test('placeholders are declared in the English file', () {
    for (final key in messageKeys(en)) {
      final names = placeholders(en[key] as String);
      if (names.isEmpty) continue;
      final meta = en['@$key'] as Map<String, dynamic>?;
      final declared =
          (meta?['placeholders'] as Map<String, dynamic>?)?.keys.toSet();
      expect(declared, names, reason: key);
    }
  });
}
