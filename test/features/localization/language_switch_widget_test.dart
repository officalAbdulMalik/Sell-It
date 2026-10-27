import 'package:cell_it/core/localization/app_locale.dart';
import 'package:cell_it/data/network/network_api_services.dart';
import 'package:cell_it/features/auth/data/repositories/login_repository.dart';
import 'package:cell_it/features/auth/presentation/bloc/signup_bloc.dart';
import 'package:cell_it/features/auth/presentation/pages/signup_page/signup_screen.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_bloc.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_event.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_state.dart';
import 'package:cell_it/features/profile/presentation/screens/settings_screen.dart';
import 'package:cell_it/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'locale_bloc_test.dart' show MemoryLocaleStorage;

/// Same wiring as main.dart: MaterialApp rebuilds from LocaleBloc.
Widget buildApp(LocaleBloc bloc, Widget home) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (_, __) => BlocProvider.value(
      value: bloc,
      child: BlocBuilder<LocaleBloc, LocaleState>(
        builder: (context, state) => MaterialApp(
          locale: state.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: home,
        ),
      ),
    ),
  );
}

void main() {
  final en = lookupAppLocalizations(AppLocale.english);
  final ur = lookupAppLocalizations(AppLocale.urdu);

  setUp(() => AppLocale.current = AppLocale.english);

  void useTallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Future<void> pickLanguage(WidgetTester tester, String code) async {
    await tester.tap(find.byKey(ValueKey('language_option_$code')));
    await tester.pumpAndSettle();
  }

  testWidgets('Signup: switching to Urdu translates the screen and flips it RTL',
      (tester) async {
    useTallScreen(tester);
    final storage = MemoryLocaleStorage();
    final bloc = LocaleBloc(storage: storage);
    addTearDown(bloc.close);

    await tester.pumpWidget(
      buildApp(
        bloc,
        BlocProvider(
          create: (_) => SignupBloc(
            loginRepository: LoginRepository(apiService: NetworkApiServices()),
          ),
          child: const SignupScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(en.joinUsToGetStarted), findsOneWidget);
    expect(find.text('English'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('language_switch_button')));
    await tester.pumpAndSettle();
    expect(find.text(en.selectLanguage), findsOneWidget);

    await pickLanguage(tester, 'ur');

    expect(find.text(ur.joinUsToGetStarted), findsOneWidget);
    expect(find.text(ur.fullName), findsOneWidget);
    expect(find.text(en.joinUsToGetStarted), findsNothing);
    expect(find.text('اردو'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text(ur.joinUsToGetStarted))),
      TextDirection.rtl,
    );
    expect(storage.saved, 'ur');

    // And back to English.
    await tester.tap(find.byKey(const ValueKey('language_switch_button')));
    await tester.pumpAndSettle();
    await pickLanguage(tester, 'en');

    expect(find.text(en.joinUsToGetStarted), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text(en.joinUsToGetStarted))),
      TextDirection.ltr,
    );
    expect(storage.saved, 'en');
  });

  testWidgets('Settings: language row opens the picker and shows the choice',
      (tester) async {
    useTallScreen(tester);
    final storage = MemoryLocaleStorage();
    final bloc = LocaleBloc(storage: storage);
    addTearDown(bloc.close);

    await tester.pumpWidget(buildApp(bloc, const SettingsScreen()));
    await tester.pumpAndSettle();

    final row = find.byKey(const ValueKey('settings_language_item'));
    expect(row, findsOneWidget);
    expect(find.text(en.language), findsOneWidget);
    expect(find.text(en.settings), findsOneWidget);

    await tester.tap(row);
    await tester.pumpAndSettle();
    await pickLanguage(tester, 'ur');

    expect(find.text(ur.settings), findsOneWidget);
    expect(find.text(ur.language), findsOneWidget);
    expect(find.text(ur.notificationSettings), findsOneWidget);
    expect(find.text('اردو'), findsOneWidget);
    expect(storage.saved, 'ur');
  });

  testWidgets('A saved Urdu choice is used on start', (tester) async {
    useTallScreen(tester);
    final bloc = LocaleBloc(storage: MemoryLocaleStorage('ur'))
      ..add(const LoadSavedLocale());
    addTearDown(bloc.close);

    await tester.pumpWidget(buildApp(bloc, const SettingsScreen()));
    await tester.pumpAndSettle();

    expect(find.text(ur.settings), findsOneWidget);
  });
}
