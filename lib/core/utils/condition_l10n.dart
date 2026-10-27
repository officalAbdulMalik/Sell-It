import 'package:cell_it/l10n/app_localizations.dart';

/// Display label for an item condition as the backend or AI sends it
/// (`new`, `USED`, `like_new`, ...). Unknown values are shown upper-cased.
String conditionLabel(AppLocalizations l10n, String raw) {
  final key = raw.trim().toLowerCase().replaceAll(RegExp(r'[\s_-]+'), ' ');
  switch (key) {
    case '':
    case 'used':
      return l10n.conditionUsed;
    case 'new':
    case 'brand new':
      return l10n.conditionNew;
    case 'like new':
      return l10n.conditionLikeNew;
    case 'refurbished':
      return l10n.conditionRefurbished;
    case 'open box':
      return l10n.conditionOpenBox;
    case 'for parts':
      return l10n.conditionForParts;
    case 'sold':
      return l10n.statusSold;
    default:
      return raw.toUpperCase();
  }
}
