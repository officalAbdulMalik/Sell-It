import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';

class LocaleState extends Equatable {
  final Locale locale;

  const LocaleState(this.locale);

  bool get isUrdu => locale.languageCode == 'ur';

  @override
  List<Object?> get props => [locale];
}
