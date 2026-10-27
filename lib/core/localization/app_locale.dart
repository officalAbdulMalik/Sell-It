import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:cell_it/l10n/app_localizations.dart';

/// App-wide access to the active language.
///
/// [LocaleBloc] keeps [current] in sync, so code without a [BuildContext]
/// (blocs, repositories, models, services) can still produce translated
/// text through [tr], and pick the right side of `{en, ur}` backend fields.
class AppLocale {
  AppLocale._();

  static const Locale english = Locale('en');
  static const Locale urdu = Locale('ur');
  static const List<Locale> supported = [english, urdu];

  static Locale _current = english;
  static Locale get current => _current;
  static String get languageCode => _current.languageCode;

  static set current(Locale locale) {
    _current = isSupported(locale) ? Locale(locale.languageCode) : english;
    // DateFormat without an explicit locale follows the app language.
    Intl.defaultLocale = _current.languageCode;
  }

  static bool isSupported(Locale locale) =>
      supported.any((l) => l.languageCode == locale.languageCode);

  /// Translations for the active language, for use outside the widget tree.
  static AppLocalizations get tr => lookupAppLocalizations(_current);
}

extension AppLocalizationsX on BuildContext {
  /// Shorthand for `AppLocalizations.of(context)!`.
  AppLocalizations get l10n => AppLocalizations.of(this) ?? AppLocale.tr;
}
