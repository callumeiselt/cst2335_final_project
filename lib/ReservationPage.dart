import 'package:flutter/material.dart';
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';

import 'CustomerRepository.dart';
import 'FlightRepository.dart';
import 'ReservationRepository.dart';

/// Page used to create and manage airline reservations.
class ReservationPage extends StatefulWidget {
  /// Creates the Reservation page.
  const ReservationPage({super.key});

  @override
  State<ReservationPage> createState() => _ReservationPageState();
}

/// Holds everything that changes on the Reservation page.
class _ReservationPageState extends State<ReservationPage> {
  /// Saves the last reservation name, encrypted, for the next launch.
  final EncryptedSharedPreferences _prefs =
  EncryptedSharedPreferences();

  /// Controller for the reservation name field.
  final TextEditingController _nameController =
  TextEditingController();

  /// Preference key: the last reservation name that was typed.
  static const String _lastNameKey = 'lastReservationName';

  /// The customer chosen for the reservation.
  Customer? _selectedCustomer;
  /// The flight chosen for the reservation.
  Flight? _selectedFlight;
  /// The reservation that was tapped. null means none is selected.
  Reservation? _selectedReservation;

  /// The travel date chosen for the reservation.
  DateTime? _travelDate;

  /// True until the databases have finished loading.
  bool _loading = true;
  /// True while the "new reservation" form is open.
  bool _adding = false;
  /// True after a failed submit, so missing fields show an error.
  bool _showErrors = false;

  /// The language in use: 'US' for American English or 'UK' for British English.
  String _language = 'US';

  /// The reservations shown in the list (kept in [ReservationRepository]).
  List<Reservation> get _reservations =>
      ReservationRepository.reservations;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// Initializes the customer, flight and reservation databases.
  Future<void> _loadData() async {
    try {
      await CustomerRepository.init();
      await FlightRepository.init();
      await ReservationRepository.init();
    } catch (e) {
      if (mounted) {
        _showMessage('Error loading data: $e');
      }
    }

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  /// Displays a Snackbar notification.
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// Formats the selected date.
  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '${date.year}-$month-$day';
  }

  /// Opens a date picker.
  Future<void> _pickDate() async {
    final today = DateTime.now();

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _travelDate ?? today,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: DateTime(today.year + 5),
    );

    if (picked != null) {
      setState(() {
        _travelDate = picked;
      });
    }
  }

  /// Starts creating a new reservation.
  Future<void> _addNewReservation() async {
    if (CustomerRepository.customers.isEmpty ||
        FlightRepository.flights.isEmpty) {
      _showMessage(
        'Add at least one customer and one flight first.',
      );
      return;
    }

    final String previousName =
    await _prefs.getString(_lastNameKey);

    if (!mounted) return;

    setState(() {
      _selectedReservation = null;
      _selectedCustomer = null;
      _selectedFlight = null;
      _travelDate = null;

      _nameController.text = previousName;

      _adding = true;
      _showErrors = false;
    });
  }

  /// Finds a customer using their database ID.
  Customer? _findCustomer(int id) {
    for (final customer in CustomerRepository.customers) {
      if (customer.id == id) {
        return customer;
      }
    }

    return null;
  }

  /// Finds a flight using its database ID.
  Flight? _findFlight(int id) {
    for (final flight in FlightRepository.flights) {
      if (flight.id == id) {
        return flight;
      }
    }

    return null;
  }

  /// Displays the selected reservation.
  void _selectReservation(Reservation reservation) {
    setState(() {
      _selectedReservation = reservation;

      _selectedCustomer =
          _findCustomer(reservation.customerId);

      _selectedFlight =
          _findFlight(reservation.flightId);

      _travelDate =
          DateTime.tryParse(reservation.travelDate);

      _nameController.text = reservation.name;

      _adding = false;
      _showErrors = false;
    });
  }

  /// Saves a new reservation after checking all fields.
  Future<void> _saveReservation() async {
    if (_nameController.text.trim().isEmpty ||
        _selectedCustomer == null ||
        _selectedFlight == null ||
        _travelDate == null) {
      setState(() => _showErrors = true);

      _showMessage('Please complete every field.');

      return;
    }

    final reservation = Reservation(
      name: _nameController.text.trim(),
      customerId: _selectedCustomer!.id,
      flightId: _selectedFlight!.id,
      travelDate: _formatDate(_travelDate!),
    );

    try {
      await ReservationRepository.addReservation(
        reservation,
      );

      await _prefs.setString(
        _lastNameKey,
        _nameController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        _adding = false;
        _selectedReservation =
            ReservationRepository.reservations.last;
      });

      _showMessage('Reservation saved successfully.');
    } catch (e) {
      _showMessage('Error saving reservation: $e');
    }
  }

  /// Confirms and deletes a reservation.
  Future<void> _deleteReservation() async {
    final reservation = _selectedReservation;

    if (reservation == null) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Reservation?'),
          content: Text(
            'Are you sure you want to delete ${reservation.name}?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    await ReservationRepository.deleteReservation(
      reservation,
    );

    if (!mounted) return;

    setState(() {
      _selectedReservation = null;
      _selectedCustomer = null;
      _selectedFlight = null;
      _travelDate = null;
      _nameController.clear();
      _adding = false;
    });

    _showMessage('Reservation deleted.');
  }

  /// Displays instructions for using the page.
  void _showHelp() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Reservation Instructions'),
          content: const Text(
            'Press Add Reservation to create a booking. '
                'Select an existing customer and flight. '
                'Choose a travel date and enter a reservation name. '
                'Press Save Reservation when finished. '
                'Select a reservation to view its details or delete it.',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  /// Displays all saved reservations.
  Widget _reservationList() {
    if (_reservations.isEmpty) {
      return const Center(
        child: Text('No reservations have been made.'),
      );
    }

    return ListView.builder(
      itemCount: _reservations.length,
      itemBuilder: (context, index) {
        final reservation = _reservations[index];

        final customer =
        _findCustomer(reservation.customerId);

        return Card(
          child: ListTile(
            leading: const Icon(
              Icons.confirmation_number_outlined,
            ),
            title: Text(reservation.name),
            subtitle: Text(
              '${customer == null ? 'Unknown customer' : '${customer.firstName} ${customer.lastName}'}\n'
                  '${reservation.travelDate}',
            ),
            isThreeLine: true,
            selected:
            _selectedReservation?.id == reservation.id,
            onTap: () => _selectReservation(reservation),
          ),
        );
      },
    );
  }

  /// Creates the reservation name TextField.
  Widget _nameField() {
    return TextField(
      controller: _nameController,
      decoration: InputDecoration(
        labelText: 'Reservation Name',
        hintText: 'My summer vacation',
        border: const OutlineInputBorder(),
        errorText:
        _showErrors && _nameController.text.trim().isEmpty
            ? 'Required'
            : null,
      ),
      onChanged: (_) {
        if (_showErrors) {
          setState(() {});
        }
      },
    );
  }

  /// Builds the form for creating a reservation.
  Widget _reservationForm() {
    final missingCustomer =
        _showErrors && _selectedCustomer == null;

    final missingFlight =
        _showErrors && _selectedFlight == null;

    final missingDate =
        _showErrors && _travelDate == null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'New Reservation',
          style: Theme.of(context).textTheme.titleLarge,
        ),

        const SizedBox(height: 16),

        _nameField(),

        const SizedBox(height: 16),

        DropdownButtonFormField<Customer>(
          initialValue: _selectedCustomer,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'Select Customer',
            border: const OutlineInputBorder(),
            errorText: missingCustomer
                ? 'Please select a customer'
                : null,
          ),
          items: CustomerRepository.customers.map((customer) {
            return DropdownMenuItem<Customer>(
              value: customer,
              child: Text(
                '${customer.firstName} ${customer.lastName}',
              ),
            );
          }).toList(),
          onChanged: (customer) {
            setState(() {
              _selectedCustomer = customer;
            });
          },
        ),

        const SizedBox(height: 16),

        DropdownButtonFormField<Flight>(
          initialValue: _selectedFlight,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'Select Flight',
            border: const OutlineInputBorder(),
            errorText: missingFlight
                ? 'Please select a flight'
                : null,
          ),
          items: FlightRepository.flights.map((flight) {
            return DropdownMenuItem<Flight>(
              value: flight,
              child: Text(
                '${flight.departureCity} → '
                    '${flight.destinationCity} '
                    '(${flight.departureTime} - '
                    '${flight.arrivalTime})',
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (flight) {
            setState(() {
              _selectedFlight = flight;
            });
          },
        ),

        const SizedBox(height: 16),

        OutlinedButton.icon(
          onPressed: _pickDate,
          icon: const Icon(Icons.calendar_month),
          label: Text(
            _travelDate == null
                ? 'Choose Travel Date'
                : 'Travel Date: ${_formatDate(_travelDate!)}',
          ),
        ),

        if (missingDate)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Please select a travel date.',
              style: TextStyle(color: Colors.red),
            ),
          ),

        const SizedBox(height: 24),

        ElevatedButton.icon(
          onPressed: _saveReservation,
          icon: const Icon(Icons.save),
          label: const Text('Save Reservation'),
        ),

        TextButton(
          onPressed: () {
            setState(() {
              _adding = false;
              _showErrors = false;
            });
          },
          child: const Text('Cancel'),
        ),
      ],
    );
  }

  /// Displays information about a selected reservation.
  Widget _reservationDetails() {
    final reservation = _selectedReservation;

    if (reservation == null) {
      return const Center(
        child: Text('Select a reservation to view details.'),
      );
    }

    final customer = _selectedCustomer;
    final flight = _selectedFlight;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          reservation.name,
          style: Theme.of(context).textTheme.headlineSmall,
        ),

        const SizedBox(height: 20),

        _detailRow(
          'Customer',
          customer == null
              ? 'Customer unavailable'
              : '${customer.firstName} ${customer.lastName}',
        ),

        _detailRow(
          'Travel Date',
          reservation.travelDate,
        ),

        _detailRow(
          'Departure',
          flight?.departureCity ?? 'Flight unavailable',
        ),

        _detailRow(
          'Destination',
          flight?.destinationCity ?? 'Flight unavailable',
        ),

        _detailRow(
          'Departure Time',
          flight?.departureTime ?? '—',
        ),

        _detailRow(
          'Arrival Time',
          flight?.arrivalTime ?? '—',
        ),

        const SizedBox(height: 24),

        OutlinedButton.icon(
          onPressed: _deleteReservation,
          icon: const Icon(Icons.delete_outline),
          label: const Text('Delete Reservation'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
          ),
        ),
      ],
    );
  }

  /// Displays a row containing a label and its value.
  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isWide =
        MediaQuery.of(context).size.width >= 700;

    final String subtitle = _language == 'US'
        ? 'Manage customers traveling on booked flights'
        : 'Manage customers travelling on booked flights';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reservations'),
        actions: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'US',
                label: Text('US'),
              ),
              ButtonSegment(
                value: 'UK',
                label: Text('UK'),
              ),
            ],
            selected: {_language},
            onSelectionChanged: (selection) {
              setState(() {
                _language = selection.first;
              });
            },
          ),

          IconButton(
            tooltip: 'Instructions',
            onPressed: _showHelp,
            icon: const Icon(Icons.help_outline),
          ),

          const SizedBox(width: 8),
        ],
      ),

      body: _loading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : Padding(
        padding: const EdgeInsets.all(16),
        child: isWide
            ? Row(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.stretch,
                children: [
                  Text(
                    subtitle,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium,
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton.icon(
                    onPressed: _addNewReservation,
                    icon: const Icon(Icons.add),
                    label: const Text(
                      'Add Reservation',
                    ),
                  ),

                  const SizedBox(height: 12),

                  Expanded(
                    child: _reservationList(),
                  ),
                ],
              ),
            ),

            const VerticalDivider(width: 24),

            Expanded(
              child: _adding
                  ? _reservationForm()
                  : _reservationDetails(),
            ),
          ],
        )
            : _adding
            ? _reservationForm()
            : _selectedReservation != null
            ? _reservationDetails()
            : Column(
          children: [
            Text(
              subtitle,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium,
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed:
                _addNewReservation,
                icon: const Icon(Icons.add),
                label: const Text(
                  'Add Reservation',
                ),
              ),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: _reservationList(),
            ),
          ],
        ),
      ),

      floatingActionButton:
      !isWide &&
          !_adding &&
          _selectedReservation != null
          ? FloatingActionButton(
        onPressed: () {
          setState(() {
            _selectedReservation = null;
          });
        },
        tooltip: 'Back to reservations',
        child: const Icon(Icons.arrow_back),
      )
          : null,
    );
  }
}