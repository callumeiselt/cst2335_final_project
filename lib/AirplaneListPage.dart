import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'AirplaneRepository.dart';

/// The text shown on the Airplane page, one map per language.
/// The two languages are American English and British English.
/// To add another language, add one more map with the same keys.
const Map<String, Map<String, String>> _text = {
  'en_US': {
    'title': 'Airplane List',
    'help': 'Help',
    'language': 'Language',
    'add': 'Add Airplane',
    'empty': 'There are no airplanes yet',
    'selectOrAdd': 'Select an airplane or press Add Airplane',
    'newTitle': 'New Airplane',
    'idTitle': 'Airplane ID',
    'type': 'Airplane type (e.g. Airbus A350)',
    'passengers': 'Number of passengers',
    'speed': 'Maximum speed (km/h)',
    'range': 'Range (kilometers)',
    'required': 'Required',
    'mustBeNumber': 'Enter a number greater than 0',
    'submit': 'Submit',
    'cancel': 'Cancel',
    'update': 'Update',
    'delete': 'Delete',
    'close': 'Close',
    'copy': 'Copy',
    'blank': 'Blank',
    'ok': 'OK',
    'copyTitle': 'Copy previous airplane?',
    'copyBody':
        'Copy the fields from the last airplane you added, or start with a blank form?',
    'deleteTitle': 'Delete airplane?',
    'deleteBody': 'This cannot be undone.',
    'fillAll': 'Please fill in all fields with valid values.',
    'added': 'Airplane added.',
    'updated': 'Airplane updated.',
    'deleted': 'Airplane deleted.',
    'helpTitle': 'How to use this page',
    'helpBody': '1. Press "Add Airplane" to open the form.\n'
        '2. Fill in every field and press Submit.\n'
        '3. Tap an airplane in the list to see its details.\n'
        '4. Press Update to save changes or Delete to remove the airplane.\n'
        '5. Use the language button to switch between American and British English.',
    'passengersWord': 'passengers',
  },
  'en_GB': {
    'title': 'Aeroplane List',
    'help': 'Help',
    'language': 'Language',
    'add': 'Add Aeroplane',
    'empty': 'There are no aeroplanes yet',
    'selectOrAdd': 'Select an aeroplane or press Add Aeroplane',
    'newTitle': 'New Aeroplane',
    'idTitle': 'Aeroplane ID',
    'type': 'Aeroplane type (e.g. Airbus A350)',
    'passengers': 'Number of passengers',
    'speed': 'Maximum speed (km/h)',
    'range': 'Range (kilometres)',
    'required': 'Required',
    'mustBeNumber': 'Enter a number greater than 0',
    'submit': 'Submit',
    'cancel': 'Cancel',
    'update': 'Update',
    'delete': 'Delete',
    'close': 'Close',
    'copy': 'Copy',
    'blank': 'Blank',
    'ok': 'OK',
    'copyTitle': 'Copy previous aeroplane?',
    'copyBody':
        'Copy the fields from the last aeroplane you added, or start with a blank form?',
    'deleteTitle': 'Delete aeroplane?',
    'deleteBody': 'This cannot be undone.',
    'fillAll': 'Please fill in all fields with valid values.',
    'added': 'Aeroplane added.',
    'updated': 'Aeroplane updated.',
    'deleted': 'Aeroplane deleted.',
    'helpTitle': 'How to use this page',
    'helpBody': '1. Press "Add Aeroplane" to open the form.\n'
        '2. Fill in every field and press Submit.\n'
        '3. Tap an aeroplane in the list to see its details.\n'
        '4. Press Update to save changes or Delete to remove the aeroplane.\n'
        '5. Use the language button to switch between American and British English.',
    'passengersWord': 'passengers',
  },
};

/// The Airplane List part of the project.
/// Tablet / desktop landscape: the list is on the left and the form is on the right.
/// Phone / portrait: the form replaces the list.
class AirplaneListPage extends StatefulWidget {
  const AirplaneListPage({super.key});

  @override
  State<AirplaneListPage> createState() => AirplaneListPageState();
}

/// Holds everything that changes on the Airplane List page.
class AirplaneListPageState extends State<AirplaneListPage> {
  /// Saves the previous airplane (and the chosen language), encrypted.
  final EncryptedSharedPreferences _prefs = EncryptedSharedPreferences();

  static const String _kType = 'lastAirplaneType';
  static const String _kPassengers = 'lastAirplanePassengers';
  static const String _kSpeed = 'lastAirplaneSpeed';
  static const String _kRange = 'lastAirplaneRange';
  static const String _kLanguage = 'airplaneLanguage';

  /// The language in use: 'en_US' or 'en_GB'.
  String _lang = 'en_US';

  /// The airplanes shown in the list (kept in AirplaneRepository).
  List<Airplane> get airplanes => AirplaneRepository.airplanes;

  /// The airplane that was tapped. null means none is selected.
  Airplane? selectedItem;

  /// True while the "new airplane" form is open.
  bool adding = false;

  /// True until the database has finished loading.
  bool _loading = true;

  /// True after a failed submit, so bad fields show an error.
  bool _showErrors = false;

  late TextEditingController _type;
  late TextEditingController _passengers;
  late TextEditingController _speed;
  late TextEditingController _range;

  /// Looks up a piece of text in the current language.
  String t(String key) => _text[_lang]![key] ?? key;

  @override
  void initState() {
    super.initState();
    _type = TextEditingController();
    _passengers = TextEditingController();
    _speed = TextEditingController();
    _range = TextEditingController();

    // Open the database, load the saved airplanes and the saved language.
    _startUp();
  }

  /// Loads the database and the saved language, then shows the page.
  Future<void> _startUp() async {
    await AirplaneRepository.init();
    final String saved = await _prefs.getString(_kLanguage);
    if (_text.containsKey(saved)) _lang = saved;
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

  /// Shows a Snackbar with a message.
  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// Turns the text in a field into a whole number, or null if it is not one.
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

  /// Switches the language and remembers the choice.
  Future<void> _setLanguage(String lang) async {
    setState(() {
      _lang = lang;
    });
    await _prefs.setString(_kLanguage, lang);
  }

  /// Saves the airplane in EncryptedSharedPreferences so it can be copied next time.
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
          title: Text(t('copyTitle')),
          content: Text(t('copyBody')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(t('copy')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(t('blank')),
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

  /// Called when an airplane in the list is tapped. Shows its details in the form.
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

  /// Submit button: checks all fields, then adds the airplane to the database and list.
  Future<void> _submit() async {
    if (!_allValid()) {
      setState(() {
        _showErrors = true;
      });
      _snack(t('fillAll'));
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
    _snack(t('added'));
  }

  /// Update button: saves the changed details of the selected airplane.
  Future<void> _update() async {
    if (!_allValid()) {
      setState(() {
        _showErrors = true;
      });
      _snack(t('fillAll'));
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
    _snack(t('updated'));
  }

  /// Delete button: asks first, then removes the airplane from the database and list.
  Future<void> _delete() async {
    final bool? sure = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(t('deleteTitle')),
        content: Text('${selectedItem!.type}\n${t('deleteBody')}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(t('delete')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(t('cancel')),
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
    _snack(t('deleted'));
  }

  /// The help action in the ActionBar: shows how to use this page.
  void _showHelp() {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(t('helpTitle')),
        content: Text(t('helpBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(t('ok')),
          ),
        ],
      ),
    );
  }

  /// Builds one text field. Shows an error after a failed submit.
  /// When [numeric] is true only digits can be typed.
  Widget _field(String label, TextEditingController controller,
      {bool numeric = false}) {
    String? error;
    if (_showErrors) {
      if (controller.text.trim().isEmpty) {
        error = t('required');
      } else if (numeric && (_number(controller) ?? 0) <= 0) {
        error = t('mustBeNumber');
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
        ),
      ),
    );
  }

  /// The list side: the Add Airplane button and the list of airplanes.
  Widget listPage() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _startAdd,
              icon: const Icon(Icons.add),
              label: Text(t('add')),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: airplanes.isEmpty
                ? Center(child: Text(t('empty')))
                : ListView.builder(
                    itemCount: airplanes.length,
                    itemBuilder: (context, rowNum) {
                      final Airplane a = airplanes[rowNum];
                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.airplanemode_active),
                          title: Text(a.type),
                          subtitle: Text(
                              '${a.passengers} ${t('passengersWord')} · ${a.maxSpeed} km/h · ${a.range} km'),
                          selected: selectedItem?.id == a.id,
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

  /// The form side: used for a new airplane and for the details of a selected one.
  Widget detailsPage() {
    if (!adding && selectedItem == null) {
      return Center(
        child: Text(t('selectOrAdd')),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            adding
                ? t('newTitle')
                : '${t('idTitle')}: ${selectedItem!.id}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _field(t('type'), _type),
          _field(t('passengers'), _passengers, numeric: true),
          _field(t('speed'), _speed, numeric: true),
          _field(t('range'), _range, numeric: true),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: adding
                ? [
                    ElevatedButton(
                      onPressed: _submit,
                      child: Text(t('submit')),
                    ),
                    OutlinedButton(
                      onPressed: _closeForm,
                      child: Text(t('cancel')),
                    ),
                  ]
                : [
                    ElevatedButton(
                      onPressed: _update,
                      child: Text(t('update')),
                    ),
                    ElevatedButton(
                      onPressed: _delete,
                      child: Text(t('delete')),
                    ),
                    OutlinedButton(
                      onPressed: _closeForm,
                      child: Text(t('close')),
                    ),
                  ],
          ),
        ],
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
        title: Text(t('title')),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            tooltip: t('language'),
            onSelected: _setLanguage,
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'en_US', child: Text('English (US)')),
              PopupMenuItem(value: 'en_GB', child: Text('English (UK)')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: t('help'),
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
