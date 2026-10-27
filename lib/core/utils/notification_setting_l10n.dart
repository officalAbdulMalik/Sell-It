import 'package:cell_it/l10n/app_localizations.dart';

/// Notification toggles are keyed (and saved) by their English names; this
/// gives the label to show for one.
String notificationSettingLabel(AppLocalizations l10n, String key) {
  switch (key) {
    case 'Push Notifications':
      return l10n.pushNotifications;
    case 'My Ads':
      return l10n.myAds;
    case 'Messages':
      return l10n.messages;
    case 'Payments':
      return l10n.payments;
    case 'Promotions & Offers':
      return l10n.promotionsOffers;
    case 'Activity':
      return l10n.activity;
    case 'Security Alerts':
      return l10n.securityAlerts;
    default:
      return key;
  }
}
