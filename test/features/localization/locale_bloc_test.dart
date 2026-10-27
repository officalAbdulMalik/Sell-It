import 'package:cell_it/core/localization/app_locale.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_bloc.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_event.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

class MemoryLocaleStorage implements LocaleStorage {
  String? saved;
  MemoryLocaleStorage([this.saved]);

  @override
  String? read() => saved;

  @override
  Future<void> write(String languageCode) async => saved = languageCode;
}

void main() {
  setUp(() => AppLocale.current = AppLocale.english);

  test('starts in English when nothing is saved', () async {
    final bloc = LocaleBloc(storage: MemoryLocaleStorage())
      ..add(const LoadSavedLocale());
    await expectLater(bloc.stream, emits(const LocaleState(Locale('en'))));
    expect(AppLocale.languageCode, 'en');
    await bloc.close();
  });

  test('restores a saved Urdu choice', () async {
    final bloc = LocaleBloc(storage: MemoryLocaleStorage('ur'))
      ..add(const LoadSavedLocale());
    await expectLater(bloc.stream, emits(const LocaleState(Locale('ur'))));
    expect(bloc.state.isUrdu, isTrue);
    expect(AppLocale.languageCode, 'ur');
    await bloc.close();
  });

  test('changing language updates state, AppLocale, Intl and storage',
      () async {
    final storage = MemoryLocaleStorage();
    final bloc = LocaleBloc(storage: storage)
      ..add(const ChangeLocale(Locale('ur')));
    await expectLater(bloc.stream, emits(const LocaleState(Locale('ur'))));
    await Future<void>.delayed(Duration.zero);
    expect(storage.saved, 'ur');
    expect(AppLocale.languageCode, 'ur');
    expect(Intl.defaultLocale, 'ur');
    expect(AppLocale.tr.language, 'زبان');

    bloc.add(const ChangeLocale(Locale('en')));
    await expectLater(bloc.stream, emits(const LocaleState(Locale('en'))));
    await Future<void>.delayed(Duration.zero);
    expect(storage.saved, 'en');
    expect(AppLocale.tr.language, 'Language');
    await bloc.close();
  });

  test('ignores unsupported languages', () async {
    final storage = MemoryLocaleStorage();
    final bloc = LocaleBloc(storage: storage)
      ..add(const ChangeLocale(Locale('fr')));
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(bloc.state.locale, const Locale('en'));
    expect(storage.saved, isNull);
    await bloc.close();
  });

  test('an unknown saved code falls back to English', () async {
    final bloc = LocaleBloc(storage: MemoryLocaleStorage('xx'))
      ..add(const LoadSavedLocale());
    await expectLater(bloc.stream, emits(const LocaleState(Locale('en'))));
    await bloc.close();
  });
}
