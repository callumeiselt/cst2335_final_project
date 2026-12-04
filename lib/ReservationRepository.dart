import 'ReservationDatabase.dart';

/// Represents a reservation made by a customer.
class Reservation {
  /// The id the database gave this reservation (0 until it is saved).
  final int id;
  /// The name the reservation is under.
  final String name;
  /// The id of the customer who made the reservation.
  final int customerId;
  /// The id of the flight that was reserved.
  final int flightId;
  /// The travel date as text.
  final String travelDate;

  /// Creates a reservation.
  Reservation({
    this.id = 0,
    required this.name,
    required this.customerId,
    required this.flightId,
    required this.travelDate,
  });
}

/// Manages reservations in the database.
class ReservationRepository {
  /// The open database. null until [init] has run.
  static ReservationDatabase? _db;

  /// Stores reservations currently loaded from the database.
  static final List<Reservation> reservations = [];

  /// Opens the database and loads reservations.
  static Future<void> init() async {
    if (_db != null) return;

    _db = ReservationDatabase();
    await loadReservations();
  }

  /// Loads all reservations from the database.
  static Future<void> loadReservations() async {
    reservations.clear();

    final rows = await _db!.getAllReservations().get();

    reservations.addAll(
      rows.map(
            (row) => Reservation(
          id: row.id,
          name: row.name,
          customerId: row.customerId,
          flightId: row.flightId,
          travelDate: row.travelDate,
        ),
      ),
    );
  }

  /// Adds a reservation to the database.
  static Future<void> addReservation(
      Reservation reservation) async {
    final int id = await _db!.saveReservation(
      reservation.name,
      reservation.customerId,
      reservation.flightId,
      reservation.travelDate,
    );

    reservations.add(
      Reservation(
        id: id,
        name: reservation.name,
        customerId: reservation.customerId,
        flightId: reservation.flightId,
        travelDate: reservation.travelDate,
      ),
    );
  }

  /// Updates an existing reservation.
  static Future<void> updateReservation(
      Reservation reservation) async {
    await _db!.updateReservation(
      reservation.name,
      reservation.customerId,
      reservation.flightId,
      reservation.travelDate,
      reservation.id,
    );

    final int index = reservations.indexWhere(
          (item) => item.id == reservation.id,
    );

    if (index != -1) {
      reservations[index] = reservation;
    }
  }

  /// Deletes a reservation from the database.
  static Future<void> deleteReservation(
      Reservation reservation) async {
    await _db!.deleteReservation(reservation.id);

    reservations.removeWhere(
          (item) => item.id == reservation.id,
    );
  }
}