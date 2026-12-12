import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final localeControllerProvider =
    StateNotifierProvider<LocaleController, Locale>((ref) {
  return LocaleController();
});

class LocaleController extends StateNotifier<Locale> {
  LocaleController([super.initial = const Locale('fr')]);

  static const supportedLocales = [
    Locale('ar'),
    Locale('fr'),
    Locale('en'),
  ];

  void setLocale(Locale newLocale) {
    if (supportedLocales.any((l) => l.languageCode == newLocale.languageCode)) {
      state = newLocale;
    }
  }

  void switchToArabic() => setLocale(const Locale('ar'));
  void switchToFrench() => setLocale(const Locale('fr'));
  void switchToEnglish() => setLocale(const Locale('en'));

  bool get isRtl => state.languageCode == 'ar';
}

extension DirectionalFormatting on String {
  String toLtrIsolate() => '\u202A$this\u202C';
}
