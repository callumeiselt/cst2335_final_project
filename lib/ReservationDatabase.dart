import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'ReservationDatabase.g.dart';

/// Database used to store airline reservations.
@DriftDatabase(include: {'Reservation.drift'})
class ReservationDatabase extends _$ReservationDatabase {
  ReservationDatabase()
      : super(driftDatabase(name: 'reservations'));

  @override
  int get schemaVersion => 1;
}