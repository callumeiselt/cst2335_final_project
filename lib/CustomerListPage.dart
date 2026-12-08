import 'package:flutter/material.dart';
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'AppTranslations.dart';
import 'CustomerRepository.dart';

/// The Customer List part of the project.
/// Tablet / desktop landscape: the list is on the left and the form is on the right.
/// Phone / portrait: the form replaces the list.
class CustomerListPage extends StatefulWidget {
  /// Creates the Customer List page.
  const CustomerListPage({super.key});

  @override
  State<CustomerListPage> createState() => CustomerListPageState();
}

/// Holds everything that changes on the Customer List page.
class CustomerListPageState extends State<CustomerListPage> {
  String t(String key) => AppTranslations.t(key);
  /// Saves the previous customer, encrypted, so it can be copied later.
  final EncryptedSharedPreferences _prefs = EncryptedSharedPreferences();

  /// Preference key: first name of the last customer that was added.
  static const String _kFirst = 'lastCustomerFirst';
  /// Preference key: last name of the last customer that was added.
  static const String _kLast = 'lastCustomerLast';
  /// Preference key: address of the last customer that was added.
  static const String _kAddress = 'lastCustomerAddress';
  /// Preference key: birthday of the last customer that was added.
  static const String _kBirthday = 'lastCustomerBirthday';

  /// The customers shown in the list (kept in CustomerRepository).
  List<Customer> get customers => CustomerRepository.customers;

  /// The customer that was tapped. null means none is selected.
  Customer? selectedItem;

  /// True while the "new customer" form is open.
  bool adding = false;

  /// True until the database has finished loading.
  bool _loading = true;

  /// True after a failed submit, so empty fields show "Required".
  bool _showErrors = false;

  /// Controller for the first name field.
  late TextEditingController _first;
  /// Controller for the last name field.
  late TextEditingController _last;
  /// Controller for the address field.
  late TextEditingController _address;
  /// Controller for the birthday field.
  late TextEditingController _birthday;

  @override
  void initState() {
    super.initState();
    _first = TextEditingController();
    _last = TextEditingController();
    _address = TextEditingController();
    _birthday = TextEditingController();

    // Load the selected language before loading the customer database.
    _loadPage();
  }


  Future<void> _loadPage() async {
    await AppTranslations.load();
    await CustomerRepository.init();
    if (mounted) {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _address.dispose();
    _birthday.dispose();
    super.dispose();
  }

  /// Puts text into the four form fields.
  void _fillForm(String f, String l, String a, String b) {
    _first.text = f;
    _last.text = l;
    _address.text = a;
    _birthday.text = b;
  }

  /// Shows a Snackbar with a message.
  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// True only when all four fields have a value.
  bool _allFilled() {
    return _first.text.trim().isNotEmpty &&
        _last.text.trim().isNotEmpty &&
        _address.text.trim().isNotEmpty &&
        _birthday.text.trim().isNotEmpty;
  }

  /// Turns a date into text like 2001-04-09.
  String _formatDate(DateTime d) {
    final String m = d.month.toString().padLeft(2, '0');
    final String day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  /// Opens a calendar so the user can choose the birthday.
  Future<void> _pickBirthday() async {
    final DateTime initial =
        DateTime.tryParse(_birthday.text) ?? DateTime(2000, 1, 1);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _birthday.text = _formatDate(picked);
      });
    }
  }

  /// Saves the customer in EncryptedSharedPreferences so it can be copied next time.
  Future<void> _saveLastCustomer(Customer c) async {
    await _prefs.setString(_kFirst, c.firstName);
    await _prefs.setString(_kLast, c.lastName);
    await _prefs.setString(_kAddress, c.address);
    await _prefs.setString(_kBirthday, c.birthday);
  }

  /// Called by the Add Customer button. If a previous customer was saved,
  /// asks whether to copy it or start with a blank form.
  Future<void> _startAdd() async {
    final String f = await _prefs.getString(_kFirst);
    final String l = await _prefs.getString(_kLast);
    final String a = await _prefs.getString(_kAddress);
    final String b = await _prefs.getString(_kBirthday);

    bool copy = false;
    if (f.isNotEmpty || l.isNotEmpty || a.isNotEmpty || b.isNotEmpty) {
      if (!mounted) return;
      final bool? answer = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext dialogContext) => AlertDialog(
          title: Text(t('customer_copy_title')),
          content: Text(t('customer_copy_body')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(t('customer_copy')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(t('customer_blank')),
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
        _fillForm(f, l, a, b);
      } else {
        _fillForm('', '', '', '');
      }
    });
  }

  /// Called when a customer in the list is tapped. Shows their details in the form.
  void _selectCustomer(Customer c) {
    setState(() {
      adding = false;
      selectedItem = c;
      _showErrors = false;
      _fillForm(c.firstName, c.lastName, c.address, c.birthday);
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

  /// Submit button: checks all fields, then adds the customer to the database and list.
  Future<void> _submit() async {
    if (!_allFilled()) {
      setState(() {
        _showErrors = true;
      });
      _snack(t('customer_fill_all'));
      return;
    }

    final Customer c = Customer(
      _first.text.trim(),
      _last.text.trim(),
      _address.text.trim(),
      _birthday.text.trim(),
    );

    await CustomerRepository.addCustomer(c);
    await _saveLastCustomer(c);

    if (!mounted) return;
    setState(() {
      adding = false;
      _showErrors = false;
      _fillForm('', '', '', '');
    });
    _snack(t('customer_added'));
  }

  /// Update button: saves the changed details of the selected customer.
  Future<void> _update() async {
    if (!_allFilled()) {
      setState(() {
        _showErrors = true;
      });
      _snack(t('customer_fill_all'));
      return;
    }

    final Customer updated = Customer(
      _first.text.trim(),
      _last.text.trim(),
      _address.text.trim(),
      _birthday.text.trim(),
      id: selectedItem!.id,
    );

    await CustomerRepository.updateCustomer(updated);

    if (!mounted) return;
    setState(() {
      selectedItem = updated;
      _showErrors = false;
    });
    _snack(t('customer_updated'));
  }

  /// Delete button: asks first, then removes the customer from the database and list.
  Future<void> _delete() async {
    final bool? sure = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(t('customer_delete_title')),
        content: Text(
            '${t('customer_delete_confirm')} ${selectedItem!.firstName} ${selectedItem!.lastName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(t('customer_delete')) ,
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(t('customer_cancel')) ,
          ),
        ],
      ),
    );

    if (sure != true) return;

    await CustomerRepository.deleteCustomer(selectedItem!);

    if (!mounted) return;
    setState(() {
      selectedItem = null;
      _fillForm('', '', '', '');
    });
    _snack(t('customer_deleted'));
  }

  /// The help action in the ActionBar: shows how to use this page.
  void _showHelp() {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(t('customer_help_title')),
        content: Text(t('customer_help_body')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(t('customer_ok')) ,
          ),
        ],
      ),
    );
  }

  /// Builds one text field. Shows "Required" when it is empty after a failed submit.
  Widget _field(String label, TextEditingController controller,
      {bool isDate = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        readOnly: isDate,
        onTap: isDate ? _pickBirthday : null,
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          labelText: label,
          suffixIcon: isDate ? const Icon(Icons.calendar_today) : null,
          errorText: (_showErrors && controller.text.trim().isEmpty)
              ? t('customer_required')
              : null,
        ),
      ),
    );
  }

  /// The list side: the Add Customer button and the list of customers.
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
              icon: const Icon(Icons.person_add),
              label: Text(t('customer_add')) ,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: customers.isEmpty
                ? Center(child: Text(t('customer_empty')))
                : ListView.builder(
              itemCount: customers.length,
              itemBuilder: (context, rowNum) {
                final Customer c = customers[rowNum];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.person),
                    title: Text('${c.firstName} ${c.lastName}'),
                    subtitle: Text(c.address),
                    selected: selectedItem?.id == c.id,
                    onTap: () => _selectCustomer(c),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// The form side: used for a new customer and for the details of a selected one.
  Widget detailsPage() {
    if (!adding && selectedItem == null) {
      return Center(
        child: Text(t('customer_select')),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            adding ? t('customer_new') : '${t('customer_id')}: ${selectedItem!.id}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _field(t('customer_first'), _first),
          _field(t('customer_last'), _last),
          _field(t('customer_address'), _address),
          _field(t('customer_birthday'), _birthday, isDate: true),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: adding
                ? [
              ElevatedButton(
                onPressed: _submit,
                child: Text(t('customer_submit')) ,
              ),
              OutlinedButton(
                onPressed: _closeForm,
                child: Text(t('customer_cancel')) ,
              ),
            ]
                : [
              ElevatedButton(
                onPressed: _update,
                child: Text(t('customer_update')) ,
              ),
              ElevatedButton(
                onPressed: _delete,
                child: Text(t('customer_delete')) ,
              ),
              OutlinedButton(
                onPressed: _closeForm,
                child: Text(t('customer_close')) ,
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
        title: Text(t('customer_title')) ,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: t('customer_help'),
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