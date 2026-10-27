import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/core/localization/app_locale.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_event.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_state.dart';

/// Reads and writes the saved language code. Injected so tests can avoid
/// SharedPreferences.
abstract class LocaleStorage {
  String? read();
  Future<void> write(String languageCode);
}

class LocaleBloc extends Bloc<LocaleEvent, LocaleState> {
  final LocaleStorage storage;

  LocaleBloc({required this.storage}) : super(LocaleState(AppLocale.current)) {
    on<LoadSavedLocale>(_onLoadSaved);
    on<ChangeLocale>(_onChange);
  }

  void _onLoadSaved(LoadSavedLocale event, Emitter<LocaleState> emit) {
    final code = storage.read();
    final locale = code == null ? AppLocale.english : Locale(code);
    AppLocale.current = locale;
    emit(LocaleState(AppLocale.current));
  }

  Future<void> _onChange(ChangeLocale event, Emitter<LocaleState> emit) async {
    if (!AppLocale.isSupported(event.locale)) return;
    AppLocale.current = event.locale;
    emit(LocaleState(AppLocale.current));
    await storage.write(AppLocale.languageCode);
  }
}
