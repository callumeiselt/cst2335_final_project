import 'AirplaneDatabase.dart' hide Airplane;

/// One airplane.
class Airplane {
  /// The id the database gave this airplane (0 until it is saved).
  final int id;

  /// The airplane type, for example "Airbus A350" or "Boeing 777".
  final String type;

  /// How many passengers the airplane can carry.
  final int passengers;

  /// The maximum speed in kilometers per hour.
  final int maxSpeed;

  /// How far the airplane can fly, in kilometers.
  final int range;

  /// id is optional so a new airplane can be built before the database gives it one.
  Airplane(this.type, this.passengers, this.maxSpeed, this.range,
      {this.id = 0});
}

/// Keeps the airplane list in memory and saves every change to the database.
class AirplaneRepository {
  /// The open database. null until [init] has run.
  static AirplaneDatabase? _db;

  /// The airplanes shown in the list.
  static final List<Airplane> airplanes = [];

  /// Opens the database and loads the airplanes. Safe to call more than once.
  static Future<void> init() async {
    if (_db != null) return;
    _db = AirplaneDatabase();
    await loadAirplanes();
  }

  /// Reads every airplane from the database into the list.
  static Future<void> loadAirplanes() async {
    airplanes.clear();
    final rows = await _db!.getAllAirplanes().get();
    airplanes.addAll(rows.map((r) => Airplane(
        r.airplaneType, r.passengers, r.maxSpeedKmh, r.rangeKm,
        id: r.id)));
  }

  /// Inserts an airplane, then adds it to the list with the id the database made.
  static Future<void> addAirplane(Airplane a) async {
    final int id = await _db!
        .saveAirplane(a.type, a.passengers, a.maxSpeed, a.range);
    airplanes.add(Airplane(a.type, a.passengers, a.maxSpeed, a.range, id: id));
  }

  /// Saves the changed details of an airplane.
  static Future<void> updateAirplane(Airplane a) async {
    await _db!
        .updateAirplane(a.type, a.passengers, a.maxSpeed, a.range, a.id);
    final int i = airplanes.indexWhere((x) => x.id == a.id);
    if (i != -1) airplanes[i] = a;
  }

  /// Deletes an airplane from the database and the list.
  static Future<void> deleteAirplane(Airplane a) async {
    await _db!.deleteAirplane(a.id);
    airplanes.removeWhere((x) => x.id == a.id);
  }
}