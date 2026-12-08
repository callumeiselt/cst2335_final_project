import 'dart:convert';

import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'package:flutter/services.dart';

/// Loads the app's English, French, and Spanish translations.
/// The selected language is shared with MainPage through airplaneLanguage.
class AppTranslations {
  AppTranslations._();

  static final EncryptedSharedPreferences _prefs =
  EncryptedSharedPreferences();

  static const String _languageKey = 'airplaneLanguage';

  static const Map<String, String> _languageFiles = {
    'en': 'assets/i18n/en.json',
    'fr': 'assets/i18n/fr.json',
    'es': 'assets/i18n/es.json',
  };

  static final Map<String, Map<String, String>> _strings = {};
  static String _language = 'en';

  static String get language => _language;

  /// Loads all translation files and the language selected on the main page.
  static Future<void> load() async {
    for (final entry in _languageFiles.entries) {
      final raw = await rootBundle.loadString(entry.value);
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _strings[entry.key] =
          decoded.map((key, value) => MapEntry(key, value.toString()));
    }

    final saved = await _prefs.getString(_languageKey);
    _language = _languageFiles.containsKey(saved) ? saved : 'en';
  }

  /// Returns translated text, or the key if a translation is missing.
  static String t(String key) => _strings[_language]?[key] ?? key;
}