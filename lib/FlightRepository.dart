import 'FlightDatabase.dart';

/// One flight.
class Flight {
  /// The id the database gave this flight (0 until it is saved).
  final int id;
  /// The city the flight leaves from.
  final String departureCity;
  /// The city the flight arrives in.
  final String destinationCity;
  /// The departure time as text, for example "9:30 AM".
  final String departureTime;
  /// The arrival time as text, for example "1:15 PM".
  final String arrivalTime;

  /// id is optional so a new flight can be built before the database gives it one.
  Flight(
      this.departureCity,
      this.destinationCity,
      this.departureTime,
      this.arrivalTime, {
        this.id = 0,
      });
}

/// Keeps the flight list in memory and saves every change to the database.
class FlightRepository {
  /// The open database. null until [init] has run.
  static FlightDatabase? _db;

  /// The flights shown in the list.
  static final List<Flight> flights = [];

  /// Opens the database and loads the flights. Safe to call more than once.
  static Future<void> init() async {
    if (_db != null) return;

    _db = FlightDatabase();
    await loadFlights();
  }

  /// Reads every flight from the database into the list.
  static Future<void> loadFlights() async {
    flights.clear();

    final rows = await _db!.getAllFlights().get();

    flights.addAll(
      rows.map(
            (r) => Flight(
          r.departureCity,
          r.destinationCity,
          r.departureTime,
          r.arrivalTime,
          id: r.id,
        ),
      ),
    );
  }

  /// Inserts [flight] into the database, then adds it to the list.
  static Future<void> addFlight(Flight flight) async {
    final int id = await _db!.saveFlight(
      flight.departureCity,
      flight.destinationCity,
      flight.departureTime,
      flight.arrivalTime,
    );

    flights.add(
      Flight(
        flight.departureCity,
        flight.destinationCity,
        flight.departureTime,
        flight.arrivalTime,
        id: id,
      ),
    );
  }

  /// Saves the changed details of [flight].
  static Future<void> updateFlight(Flight flight) async {
    await _db!.updateFlight(
      flight.departureCity,
      flight.destinationCity,
      flight.departureTime,
      flight.arrivalTime,
      flight.id,
    );

    final int index = flights.indexWhere(
          (item) => item.id == flight.id,
    );

    if (index != -1) {
      flights[index] = flight;
    }
  }

  /// Deletes [flight] from the database and the list.
  static Future<void> deleteFlight(Flight flight) async {
    await _db!.deleteFlight(flight.id);

    flights.removeWhere(
          (item) => item.id == flight.id,
    );
  }
}