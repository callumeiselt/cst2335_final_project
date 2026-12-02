import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'AirplaneDatabase.g.dart';

/// The database that stores the airplanes.
@DriftDatabase(
  include: {'Airplane.drift'},
)
class AirplaneDatabase extends _$AirplaneDatabase {
  /// Opens a database file named "airplanes", separate from the other databases.
  AirplaneDatabase() : super(driftDatabase(name: 'airplanes'));

  @override
  int get schemaVersion => 1;
}
