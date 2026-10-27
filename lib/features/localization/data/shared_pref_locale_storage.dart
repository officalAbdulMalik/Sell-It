import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_bloc.dart';

class SharedPrefLocaleStorage implements LocaleStorage {
  @override
  String? read() => SharedPref.instance.getLanguageCode();

  @override
  Future<void> write(String languageCode) =>
      SharedPref.instance.saveLanguageCode(languageCode);
}
