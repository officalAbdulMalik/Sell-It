import 'package:cell_it/core/localization/app_locale.dart';
import 'package:cell_it/features/chat/presentation/widgets/offer_bottom_sheet.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_bloc.dart';
import 'package:cell_it/features/my_ads/data/repository/my_ads_repository.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/pages/my_ads_screen.dart';
import 'package:cell_it/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'language_switch_widget_test.dart' show buildApp;
import 'locale_bloc_test.dart' show MemoryLocaleStorage;

/// Opens screens that read translations while they start up, in both
/// languages. Reading translations from initState throws, so these catch that.
void main() {
  void useTallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Future<void> open(WidgetTester tester, String code, Widget screen) async {
    useTallScreen(tester);
    AppLocale.current = Locale(code);
    final bloc = LocaleBloc(storage: MemoryLocaleStorage(code));
    addTearDown(bloc.close);
    await tester.pumpWidget(buildApp(bloc, screen));
    await tester.pump();
  }

  for (final code in ['en', 'ur']) {
    final l10n = lookupAppLocalizations(Locale(code));

    testWidgets('My Ads opens in $code', (tester) async {
      await open(
        tester,
        code,
        BlocProvider(
          create: (_) => MyAdsBloc(repository: MyAdsRepository()),
          child: const MyAdsScreen(),
        ),
      );
      expect(tester.takeException(), isNull);
      final greetings = [
        l10n.goodMorning,
        l10n.goodAfternoonPlain,
        l10n.goodEvening,
      ];
      expect(
        greetings.any((g) => find.textContaining(g).evaluate().isNotEmpty),
        isTrue,
      );
    });

    testWidgets('Make an Offer opens in $code', (tester) async {
      await open(
        tester,
        code,
        const Scaffold(body: OfferBottomSheet(adPrice: 1000)),
      );
      expect(tester.takeException(), isNull);
      expect(find.text(l10n.makeAnOffer), findsOneWidget);
      expect(find.textContaining(l10n.bestChance), findsOneWidget);
    });
  }
}
