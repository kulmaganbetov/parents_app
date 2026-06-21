import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/l10n/app_strings.dart';

class LocaleProvider extends ChangeNotifier {
  static const _localeKey = 'pm_locale';

  AppLanguage _language = AppLanguage.kk;

  AppLanguage get language => _language;
  Locale get locale => _language == AppLanguage.kk
      ? const Locale('kk')
      : const Locale('ru');

  String t(String key) => AppStrings.get(key, _language);

  Future<void> loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_localeKey);
    if (code == 'ru') {
      _language = AppLanguage.ru;
    } else {
      _language = AppLanguage.kk;
    }
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage lang) async {
    _language = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, lang.name);
    notifyListeners();
  }
}
