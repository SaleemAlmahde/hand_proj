
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleNotifier extends Notifier<Locale> {
  bool _userChangedLocale = false;

  @override
  Locale build() {
    unawaited(_loadSavedLocale());
    return const Locale('ar');
  }

  Future<void> _loadSavedLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLanguage = prefs.getString('language_code');

    if (_userChangedLocale) return;

    if (savedLanguage == 'ar' || savedLanguage == 'en') {
      state = Locale(savedLanguage!);
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (locale.languageCode != 'ar' &&
        locale.languageCode != 'en') {
      return;
    }

    _userChangedLocale = true;

    if (state != locale) {
      state = locale;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', locale.languageCode);
  }

  Future<void> toggleLocale() async {
    final newLocale = state.languageCode == 'ar'
        ? const Locale('en')
        : const Locale('ar');

    await setLocale(newLocale);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);
