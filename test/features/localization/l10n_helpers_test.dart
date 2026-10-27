import 'package:cell_it/core/localization/app_locale.dart';
import 'package:cell_it/core/services/location_service.dart';
import 'package:cell_it/core/utils/condition_l10n.dart';
import 'package:cell_it/core/utils/date_formatter.dart';
import 'package:cell_it/core/utils/gender_l10n.dart';
import 'package:cell_it/core/utils/localized_text.dart';
import 'package:cell_it/core/utils/notification_setting_l10n.dart';
import 'package:cell_it/features/create_ad/data/models/category_field_l10n.dart';
import 'package:cell_it/features/my_ads/presentation/utils/my_ads_l10n.dart';
import 'package:cell_it/features/search/presentation/widgets/filter/filter_segmented_control.dart';
import 'package:cell_it/features/search/presentation/widgets/sort_by_bottom_sheet.dart';
import 'package:cell_it/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  final en = lookupAppLocalizations(AppLocale.english);
  final ur = lookupAppLocalizations(AppLocale.urdu);

  setUpAll(initializeDateFormatting);
  tearDown(() => AppLocale.current = AppLocale.english);

  group('localizedText', () {
    const field = {'en': 'Earbuds', 'ur': 'ایئر بڈز', 'ru': 'Earbuds ru'};

    test('follows the active language', () {
      AppLocale.current = AppLocale.english;
      expect(localizedText(field), 'Earbuds');
      AppLocale.current = AppLocale.urdu;
      expect(localizedText(field), 'ایئر بڈز');
    });

    test('falls back to English when the Urdu text is missing', () {
      AppLocale.current = AppLocale.urdu;
      expect(localizedText({'en': 'Earbuds', 'ur': ''}), 'Earbuds');
      expect(localizedText('plain'), 'plain');
    });
  });

  test('time ago is translated', () {
    final twoDaysAgo = DateTime.now().subtract(const Duration(days: 2));
    AppLocale.current = AppLocale.english;
    expect(DateFormatter.timeAgo(twoDaysAgo), '2d ago');
    AppLocale.current = AppLocale.urdu;
    expect(DateFormatter.timeAgo(twoDaysAgo), '2 دن پہلے');
    expect(DateFormatter.timeAgo(DateTime.now()), ur.justNow);
  });

  test('gender is shown translated but saved in English', () {
    expect(GenderL10n.label(ur, 'Female'), ur.genderFemale);
    for (final value in GenderL10n.values) {
      expect(GenderL10n.toValue(GenderL10n.label(ur, value)), value);
      expect(GenderL10n.toValue(GenderL10n.label(en, value)), value);
    }
    expect(GenderL10n.toValue('Other text'), 'Other text');
  });

  test('conditions map to translated badges', () {
    expect(conditionLabel(ur, 'used'), ur.conditionUsed);
    expect(conditionLabel(ur, 'NEW'), ur.conditionNew);
    expect(conditionLabel(ur, 'like_new'), ur.conditionLikeNew);
    expect(conditionLabel(ur, 'SOLD'), ur.statusSold);
    expect(conditionLabel(en, ''), 'USED');
    expect(conditionLabel(en, 'mint'), 'MINT');
  });

  test('location status codes are translated, place names are not', () {
    expect(LocationService.displayName(ur, 'All Locations'), ur.allLocations);
    expect(
      LocationService.displayName(ur, 'Permission Denied'),
      ur.permissionDenied,
    );
    expect(LocationService.displayName(ur, 'Lahore, Pakistan'),
        'Lahore, Pakistan');
  });

  test('filter and sort options keep English values, show translations', () {
    expect(filterOptionLabel(ur, 'This week'), ur.filterThisWeek);
    expect(filterOptionLabel(ur, '25 km'), ur.distanceKm(25));
    expect(filterOptionLabel(ur, 'Something'), 'Something');
    expect(sortOptionLabel(ur, 'price_low'), ur.sortPriceLow);
    expect(sortOptionLabel(ur, 'priceLow'), ur.sortPriceLow);
    expect(sortOptionLabel(en, 'unknown'), en.sortNewest);
  });

  test('My Ads tabs, statuses and weekdays', () {
    expect(MyAdsL10n.tab(ur, 'Pending'), ur.tabPending);
    expect(MyAdsL10n.status(ur, 'active'), ur.statusActive);
    expect(MyAdsL10n.status(en, 'archived'), 'ARCHIVED');
    expect(MyAdsL10n.weekday(ur, 'Web'), ur.dayWed);
    expect(MyAdsL10n.weekday(en, 'thursday'), 'Thu');
  });

  test('notification toggles and detail fields', () {
    expect(notificationSettingLabel(ur, 'My Ads'), ur.myAds);
    expect(CategoryFieldL10n.name(ur, 'Fuel Type'), ur.fieldFuelType);
    expect(CategoryFieldL10n.value(ur, 'Petrol'), ur.valuePetrol);
    expect(CategoryFieldL10n.value(ur, '128 GB'), '128 GB');
    expect(CategoryFieldL10n.hint(ur, 'e.g. 256 GB'), ur.exampleHint('256 GB'));
  });
}
