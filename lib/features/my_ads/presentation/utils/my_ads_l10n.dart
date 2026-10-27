import 'package:cell_it/l10n/app_localizations.dart';

/// Tab names and ad statuses stay English in code (they drive filtering and
/// API calls); these turn them into text for the screen.
class MyAdsL10n {
  static String tab(AppLocalizations l10n, String tab) {
    switch (tab.toLowerCase()) {
      case 'all':
        return l10n.all;
      case 'active':
        return l10n.tabActive;
      case 'pending':
        return l10n.tabPending;
      case 'rejected':
        return l10n.tabRejected;
      case 'inactive':
        return l10n.tabInactive;
      case 'analytics':
        return l10n.tabAnalytics;
      case 'overview':
        return l10n.overview;
      case 'details':
        return l10n.details;
      case 'photos':
        return l10n.photos;
      default:
        return tab;
    }
  }

  static String status(AppLocalizations l10n, String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return l10n.statusActive;
      case 'pending':
        return l10n.statusPending;
      case 'rejected':
        return l10n.statusRejected;
      case 'inactive':
        return l10n.statusInactive;
      case 'paused':
        return l10n.statusPaused;
      case 'sold':
        return l10n.statusSold;
      case 'draft':
        return l10n.statusDraft;
      default:
        return status.toUpperCase();
    }
  }

  /// Short weekday name from "Mon", "tues", "Wednesday", ...
  static String weekday(AppLocalizations l10n, String raw) {
    final lower = raw.trim().toLowerCase();
    if (lower.startsWith('mon')) return l10n.dayMon;
    if (lower.startsWith('tue')) return l10n.dayTue;
    if (lower.startsWith('wed') || lower == 'web') return l10n.dayWed;
    if (lower.startsWith('thu')) return l10n.dayThu;
    if (lower.startsWith('fri')) return l10n.dayFri;
    if (lower.startsWith('sat')) return l10n.daySat;
    if (lower.startsWith('sun')) return l10n.daySun;
    return raw;
  }
}
