import 'dart:convert';

import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'AirplaneRepository.dart';

/// The Airplane List part of the project.
///
/// On a tablet or desktop in landscape the list is on the left and the form
/// is on the right. On a phone (or in portrait) the form replaces the list.
class AirplaneListPage extends StatefulWidget {
  /// Creates the Airplane List page.
  const AirplaneListPage({super.key});

  @override
  State<AirplaneListPage> createState() => AirplaneListPageState();
}

/// Holds everything that changes on the Airplane List page.
class AirplaneListPageState extends State<AirplaneListPage> {
  /// Saves the previous airplane and the chosen language, encrypted.
  final EncryptedSharedPreferences _prefs = EncryptedSharedPreferences();

  /// Preference key: type of the last airplane that was added.
  static const String _kType = 'lastAirplaneType';

  /// Preference key: passengers of the last airplane that was added.
  static const String _kPassengers = 'lastAirplanePassengers';

  /// Preference key: maximum speed of the last airplane that was added.
  static const String _kSpeed = 'lastAirplaneSpeed';

  /// Preference key: range of the last airplane that was added.
  static const String _kRange = 'lastAirplaneRange';

  /// Preference key: the language the user picked.
  static const String _kLanguage = 'airplaneLanguage';

  /// The languages the page supports, and the JSON file each one is loaded from.
  static const Map<String, String> _languageFiles = {
    'en': 'assets/i18n/en.json',
    'fr': 'assets/i18n/fr.json',
    'es': 'assets/i18n/es.json',
  };

  /// The loaded translations: language code -> (key -> text).
  final Map<String, Map<String, String>> _strings = {};

  /// The language in use: 'en', 'fr' or 'es'.
  String _lang = 'en';

  /// The airplanes shown in the list (kept in [AirplaneRepository]).
  List<Airplane> get airplanes => AirplaneRepository.airplanes;

  /// The airplane that was tapped. null means none is selected.
  Airplane? selectedItem;

  /// True while the "new airplane" form is open.
  bool adding = false;

  /// True until the database and translations have finished loading.
  bool _loading = true;

  /// True after a failed submit, so bad fields show an error.
  bool _showErrors = false;

  /// Controller for the airplane type field.
  late TextEditingController _type;

  /// Controller for the passengers field.
  late TextEditingController _passengers;

  /// Controller for the maximum speed field.
  late TextEditingController _speed;

  /// Controller for the range field.
  late TextEditingController _range;

  /// Looks up a piece of text in the current language.
  /// Returns the key itself if the text is missing.
  String t(String key) => _strings[_lang]?[key] ?? key;

  @override
  void initState() {
    super.initState();
    _type = TextEditingController();
    _passengers = TextEditingController();
    _speed = TextEditingController();
    _range = TextEditingController();
    _startUp();
  }

  /// Loads the translations, the database and the saved language,
  /// then shows the page.
  Future<void> _startUp() async {
    for (final MapEntry<String, String> e in _languageFiles.entries) {
      final String raw = await rootBundle.loadString(e.value);
      final Map<String, dynamic> decoded = jsonDecode(raw) as Map<String, dynamic>;
      _strings[e.key] = decoded.map((k, v) => MapEntry(k, v.toString()));
    }
    await AirplaneRepository.init();
    final String saved = await _prefs.getString(_kLanguage);
    if (_languageFiles.containsKey(saved)) _lang = saved;
    if (mounted) {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _type.dispose();
    _passengers.dispose();
    _speed.dispose();
    _range.dispose();
    super.dispose();
  }

  /// Puts text into the four form fields.
  void _fillForm(String type, String passengers, String speed, String range) {
    _type.text = type;
    _passengers.text = passengers;
    _speed.text = speed;
    _range.text = range;
  }

  /// Shows a Snackbar with [message].
  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  /// Turns the text in [c] into a whole number, or null if it is not one.
  int? _number(TextEditingController c) => int.tryParse(c.text.trim());

  /// True when the type is filled in and the three numbers are greater than 0.
  bool _allValid() {
    final int? p = _number(_passengers);
    final int? s = _number(_speed);
    final int? r = _number(_range);
    return _type.text.trim().isNotEmpty &&
        p != null &&
        p > 0 &&
        s != null &&
        s > 0 &&
        r != null &&
        r > 0;
  }

  /// Switches to [lang] and remembers the choice.
  Future<void> _setLanguage(String lang) async {
    setState(() {
      _lang = lang;
    });
    await _prefs.setString(_kLanguage, lang);
  }

  /// Saves [a] in EncryptedSharedPreferences so it can be copied next time.
  Future<void> _saveLastAirplane(Airplane a) async {
    await _prefs.setString(_kType, a.type);
    await _prefs.setString(_kPassengers, a.passengers.toString());
    await _prefs.setString(_kSpeed, a.maxSpeed.toString());
    await _prefs.setString(_kRange, a.range.toString());
  }

  /// Called by the Add Airplane button. If a previous airplane was saved,
  /// asks whether to copy it or start with a blank form.
  Future<void> _startAdd() async {
    final String type = await _prefs.getString(_kType);
    final String p = await _prefs.getString(_kPassengers);
    final String s = await _prefs.getString(_kSpeed);
    final String r = await _prefs.getString(_kRange);

    bool copy = false;
    if (type.isNotEmpty || p.isNotEmpty || s.isNotEmpty || r.isNotEmpty) {
      if (!mounted) return;
      final bool? answer = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext dialogContext) => AlertDialog(
          title: Text(t('airplane_copy_title')),
          content: Text(t('airplane_copy_body')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(t('airplane_blank')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(t('airplane_copy')),
            ),
          ],
        ),
      );
      copy = answer ?? false;
    }

    if (!mounted) return;
    setState(() {
      selectedItem = null;
      adding = true;
      _showErrors = false;
      if (copy) {
        _fillForm(type, p, s, r);
      } else {
        _fillForm('', '', '', '');
      }
    });
  }

  /// Called when [a] is tapped in the list. Shows its details in the form.
  void _selectAirplane(Airplane a) {
    setState(() {
      adding = false;
      selectedItem = a;
      _showErrors = false;
      _fillForm(a.type, a.passengers.toString(), a.maxSpeed.toString(),
          a.range.toString());
    });
  }

  /// Closes the form without saving anything.
  void _closeForm() {
    setState(() {
      adding = false;
      selectedItem = null;
      _showErrors = false;
      _fillForm('', '', '', '');
    });
  }

  /// Submit button: checks all fields, then adds the airplane to the
  /// database and the list.
  Future<void> _submit() async {
    if (!_allValid()) {
      setState(() {
        _showErrors = true;
      });
      _snack(t('airplane_fill_all'));
      return;
    }

    final Airplane a = Airplane(
      _type.text.trim(),
      _number(_passengers)!,
      _number(_speed)!,
      _number(_range)!,
    );

    await AirplaneRepository.addAirplane(a);
    await _saveLastAirplane(a);

    if (!mounted) return;
    setState(() {
      adding = false;
      _showErrors = false;
      _fillForm('', '', '', '');
    });
    _snack(t('airplane_added'));
  }

  /// Update button: saves the changed details of the selected airplane.
  Future<void> _update() async {
    if (!_allValid()) {
      setState(() {
        _showErrors = true;
      });
      _snack(t('airplane_fill_all'));
      return;
    }

    final Airplane updated = Airplane(
      _type.text.trim(),
      _number(_passengers)!,
      _number(_speed)!,
      _number(_range)!,
      id: selectedItem!.id,
    );

    await AirplaneRepository.updateAirplane(updated);

    if (!mounted) return;
    setState(() {
      selectedItem = updated;
      _showErrors = false;
    });
    _snack(t('airplane_updated'));
  }

  /// Delete button: asks first, then removes the airplane from the
  /// database and the list.
  Future<void> _delete() async {
    final bool? sure = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(t('airplane_delete_title')),
        content: Text('${selectedItem!.type}\n${t('airplane_delete_body')}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(t('airplane_cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(t('airplane_delete')),
          ),
        ],
      ),
    );

    if (sure != true) return;

    await AirplaneRepository.deleteAirplane(selectedItem!);

    if (!mounted) return;
    setState(() {
      selectedItem = null;
      _fillForm('', '', '', '');
    });
    _snack(t('airplane_deleted'));
  }

  /// The help action in the ActionBar: shows how to use this page.
  void _showHelp() {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        icon: const Icon(Icons.help_outline),
        title: Text(t('airplane_help_title')),
        content: SingleChildScrollView(child: Text(t('airplane_help_body'))),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(t('airplane_ok')),
          ),
        ],
      ),
    );
  }

  /// Builds one text field with the label [label] and the controller
  /// [controller]. Shows an error after a failed submit.
  /// When [numeric] is true only digits can be typed.
  Widget _field(String label, TextEditingController controller,
      {bool numeric = false, IconData? icon}) {
    String? error;
    if (_showErrors) {
      if (controller.text.trim().isEmpty) {
        error = t('airplane_required');
      } else if (numeric && (_number(controller) ?? 0) <= 0) {
        error = t('airplane_must_be_number');
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: numeric ? TextInputType.number : TextInputType.text,
        inputFormatters:
        numeric ? [FilteringTextInputFormatter.digitsOnly] : null,
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          labelText: label,
          errorText: error,
          prefixIcon: icon == null ? null : Icon(icon),
        ),
      ),
    );
  }

  /// The list side: the Add Airplane button and the list of airplanes.
  Widget listPage() {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: _startAdd,
              icon: const Icon(Icons.add),
              label: Text(t('airplane_add')),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: airplanes.isEmpty
                ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.airplanemode_inactive,
                      size: 56, color: colors.outline),
                  const SizedBox(height: 12),
                  Text(t('airplane_empty'),
                      style: TextStyle(color: colors.outline)),
                ],
              ),
            )
                : ListView.separated(
              itemCount: airplanes.length,
              separatorBuilder: (context, i) => const SizedBox(height: 8),
              itemBuilder: (context, rowNum) {
                final Airplane a = airplanes[rowNum];
                final bool isSelected = selectedItem?.id == a.id;
                return Card(
                  margin: EdgeInsets.zero,
                  color: isSelected ? colors.primaryContainer : null,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      child: const Icon(Icons.airplanemode_active),
                    ),
                    title: Text(a.type,
                        style:
                        const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                        '${a.passengers} ${t('airplane_passengers_word')}  ·  ${a.maxSpeed} km/h  ·  ${a.range} km'),
                    trailing: const Icon(Icons.chevron_right),
                    selected: isSelected,
                    onTap: () => _selectAirplane(a),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// The form side: used for a new airplane and for the details of a
  /// selected one.
  Widget detailsPage() {
    final ColorScheme colors = Theme.of(context).colorScheme;

    if (!adding && selectedItem == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.touch_app_outlined, size: 56, color: colors.outline),
            const SizedBox(height: 12),
            Text(t('airplane_select_or_add'),
                style: TextStyle(color: colors.outline)),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                adding
                    ? t('airplane_new_title')
                    : '${t('airplane_id_title')}: ${selectedItem!.id}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),
              _field(t('airplane_type'), _type, icon: Icons.flight),
              _field(t('airplane_passengers'), _passengers,
                  numeric: true, icon: Icons.people),
              _field(t('airplane_speed'), _speed,
                  numeric: true, icon: Icons.speed),
              _field(t('airplane_range'), _range,
                  numeric: true, icon: Icons.straighten),
              const SizedBox(height: 4),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: adding
                    ? [
                  FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.check),
                    label: Text(t('airplane_submit')),
                  ),
                  OutlinedButton(
                    onPressed: _closeForm,
                    child: Text(t('airplane_cancel')),
                  ),
                ]
                    : [
                  FilledButton.icon(
                    onPressed: _update,
                    icon: const Icon(Icons.save),
                    label: Text(t('airplane_update')),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                        foregroundColor: colors.error),
                    onPressed: _delete,
                    icon: const Icon(Icons.delete_outline),
                    label: Text(t('airplane_delete')),
                  ),
                  TextButton(
                    onPressed: _closeForm,
                    child: Text(t('airplane_close')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Chooses the layout from the screen size and orientation.
  Widget reactiveLayout() {
    final Size size = MediaQuery.of(context).size;

    if (size.width > size.height && size.width > 720) {
      // Tablet / desktop landscape: list on the left, form on the right.
      return Row(
        children: [
          Expanded(flex: 2, child: listPage()),
          const VerticalDivider(width: 1),
          Expanded(flex: 3, child: detailsPage()),
        ],
      );
    } else {
      // Phone / portrait: the form replaces the list.
      if (adding || selectedItem != null) {
        return detailsPage();
      } else {
        return listPage();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(t('airplane_title')),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            tooltip: t('airplane_language'),
            onSelected: _setLanguage,
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'en', child: Text('English')),
              PopupMenuItem(value: 'fr', child: Text('Français')),
              PopupMenuItem(value: 'es', child: Text('Español')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: t('airplane_help'),
            onPressed: _showHelp,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : reactiveLayout(),
    );
  }
}