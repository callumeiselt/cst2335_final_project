import 'dart:convert';

import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'AirplaneListPage.dart';
import 'CustomerListPage.dart';
import 'FlightListPage.dart';
import 'ReservationPage.dart';

/// Starts the app.
void main() {
  runApp(const MyApp());
}

/// The root of the app. Each button on the main page goes to one route.
class MyApp extends StatelessWidget {
  /// Creates the root of the app.
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CST2335 Final Project',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const MainPage(),
        '/customers': (context) => const CustomerListPage(),
        '/airplanes': (context) => const AirplaneListPage(),
        '/flights': (context) => const FlightListPage(),
        '/reservations': (context) => const ReservationPage(),
      },
    );
  }
}

/// The main page. It has 4 buttons, one for each team member's part,
/// and a language button in the ActionBar.
class MainPage extends StatefulWidget {
  /// Creates the main page.
  const MainPage({super.key});

  @override
  State<MainPage> createState() => MainPageState();
}

/// Holds the language and translations of the main page.
class MainPageState extends State<MainPage> {
  /// Stores the chosen language, encrypted. The Airplane page reads the
  /// same key, so one choice applies to both pages.
  final EncryptedSharedPreferences _prefs = EncryptedSharedPreferences();

  /// Preference key for the chosen language.
  static const String _kLanguage = 'airplaneLanguage';

  /// The languages the app supports and the JSON file for each one.
  static const Map<String, String> _languageFiles = {
    'en': 'assets/i18n/en.json',
    'fr': 'assets/i18n/fr.json',
    'es': 'assets/i18n/es.json',
  };

  /// The loaded translations: language code -> (key -> text).
  final Map<String, Map<String, String>> _strings = {};

  /// The language in use.
  String _lang = 'en';

  /// Looks up a piece of text in the current language.
  /// Returns the key itself if the text is missing.
  String t(String key) => _strings[_lang]?[key] ?? key;

  @override
  void initState() {
    super.initState();
    _startUp();
  }

  /// Loads every translation file and the saved language.
  Future<void> _startUp() async {
    for (final MapEntry<String, String> e in _languageFiles.entries) {
      final String raw = await rootBundle.loadString(e.value);
      final Map<String, dynamic> decoded =
      jsonDecode(raw) as Map<String, dynamic>;
      _strings[e.key] = decoded.map((k, v) => MapEntry(k, v.toString()));
    }
    await _loadSavedLanguage();
  }

  /// Reads the saved language and shows it.
  Future<void> _loadSavedLanguage() async {
    final String saved = await _prefs.getString(_kLanguage);
    if (!mounted) return;
    setState(() {
      if (_languageFiles.containsKey(saved)) _lang = saved;
    });
  }

  /// Switches to [lang] and remembers the choice.
  Future<void> _setLanguage(String lang) async {
    setState(() {
      _lang = lang;
    });
    await _prefs.setString(_kLanguage, lang);
  }

  /// Opens [route], then reloads the language in case it was changed there.
  Future<void> _open(String route) async {
    await Navigator.pushNamed(context, route);
    await _loadSavedLanguage();
  }

  /// Builds one menu card with a coloured icon, a title and a short
  /// description. Tapping it opens [route].
  Widget _menuCard(String title, String subtitle, IconData icon, Color color,
      String route) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(route),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(icon, size: 30, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: TextStyle(
                            fontSize: 14,
                            color: Theme.of(context).colorScheme.outline)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right,
                  color: Theme.of(context).colorScheme.outline),
            ],
          ),
        ),
      ),
    );
  }

  /// The language names shown in the side menu, by language code.
  static const Map<String, String> _languageNames = {
    'en': 'English',
    'fr': 'Français',
    'es': 'Español',
  };

  /// The slide-out menu opened by the sandwich button. It lists the
  /// languages, marks the one in use, and says more are coming.
  Widget _languageDrawer() {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
              color: colors.primaryContainer,
              child: Row(
                children: [
                  Icon(Icons.language, size: 32, color: colors.primary),
                  const SizedBox(width: 12),
                  Text(t('main_language'),
                      style: Theme.of(context).textTheme.titleLarge),
                ],
              ),
            ),
            for (final MapEntry<String, String> e in _languageNames.entries)
              ListTile(
                title: Text(e.value),
                selected: _lang == e.key,
                trailing: _lang == e.key ? const Icon(Icons.check) : null,
                onTap: () {
                  _setLanguage(e.key);
                  Navigator.pop(context);
                },
              ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                t('main_more_languages'),
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: colors.outline, fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(t('main_title')),
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.language),
            tooltip: t('main_language'),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      drawer: _languageDrawer(),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primaryContainer,
              Theme.of(context).colorScheme.surface,
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.flight_takeoff,
                      size: 64, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 12),
                  Text(
                    t('main_subtitle'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 28),
                  _menuCard(t('main_customers'), t('main_customers_sub'),
                      Icons.people, Colors.indigo, '/customers'),
                  const SizedBox(height: 16),
                  _menuCard(t('main_airplanes'), t('main_airplanes_sub'),
                      Icons.airplanemode_active, Colors.teal, '/airplanes'),
                  const SizedBox(height: 16),
                  _menuCard(t('main_flights'), t('main_flights_sub'),
                      Icons.flight_takeoff, Colors.orange, '/flights'),
                  const SizedBox(height: 16),
                  _menuCard(
                      t('main_reservations'),
                      t('main_reservations_sub'),
                      Icons.confirmation_number,
                      Colors.pink,
                      '/reservations'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}