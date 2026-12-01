// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ReservationDatabase.dart';

// ignore_for_file: type=lint
class Reservations extends Table with TableInfo<Reservations, Reservation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Reservations(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  late final GeneratedColumn<int> customerId = GeneratedColumn<int>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _flightIdMeta = const VerificationMeta(
    'flightId',
  );
  late final GeneratedColumn<int> flightId = GeneratedColumn<int>(
    'flight_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _travelDateMeta = const VerificationMeta(
    'travelDate',
  );
  late final GeneratedColumn<String> travelDate = GeneratedColumn<String>(
    'travel_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    customerId,
    flightId,
    travelDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reservations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reservation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('flight_id')) {
      context.handle(
        _flightIdMeta,
        flightId.isAcceptableOrUnknown(data['flight_id']!, _flightIdMeta),
      );
    } else if (isInserting) {
      context.missing(_flightIdMeta);
    }
    if (data.containsKey('travel_date')) {
      context.handle(
        _travelDateMeta,
        travelDate.isAcceptableOrUnknown(data['travel_date']!, _travelDateMeta),
      );
    } else if (isInserting) {
      context.missing(_travelDateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Reservation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reservation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}customer_id'],
      )!,
      flightId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}flight_id'],
      )!,
      travelDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}travel_date'],
      )!,
    );
  }

  @override
  Reservations createAlias(String alias) {
    return Reservations(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Reservation extends DataClass implements Insertable<Reservation> {
  final int id;
  final String name;
  final int customerId;
  final int flightId;
  final String travelDate;
  const Reservation({
    required this.id,
    required this.name,
    required this.customerId,
    required this.flightId,
    required this.travelDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['customer_id'] = Variable<int>(customerId);
    map['flight_id'] = Variable<int>(flightId);
    map['travel_date'] = Variable<String>(travelDate);
    return map;
  }

  ReservationsCompanion toCompanion(bool nullToAbsent) {
    return ReservationsCompanion(
      id: Value(id),
      name: Value(name),
      customerId: Value(customerId),
      flightId: Value(flightId),
      travelDate: Value(travelDate),
    );
  }

  factory Reservation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reservation(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      customerId: serializer.fromJson<int>(json['customer_id']),
      flightId: serializer.fromJson<int>(json['flight_id']),
      travelDate: serializer.fromJson<String>(json['travel_date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'customer_id': serializer.toJson<int>(customerId),
      'flight_id': serializer.toJson<int>(flightId),
      'travel_date': serializer.toJson<String>(travelDate),
    };
  }

  Reservation copyWith({
    int? id,
    String? name,
    int? customerId,
    int? flightId,
    String? travelDate,
  }) => Reservation(
    id: id ?? this.id,
    name: name ?? this.name,
    customerId: customerId ?? this.customerId,
    flightId: flightId ?? this.flightId,
    travelDate: travelDate ?? this.travelDate,
  );
  Reservation copyWithCompanion(ReservationsCompanion data) {
    return Reservation(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      flightId: data.flightId.present ? data.flightId.value : this.flightId,
      travelDate: data.travelDate.present
          ? data.travelDate.value
          : this.travelDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reservation(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('customerId: $customerId, ')
          ..write('flightId: $flightId, ')
          ..write('travelDate: $travelDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, customerId, flightId, travelDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reservation &&
          other.id == this.id &&
          other.name == this.name &&
          other.customerId == this.customerId &&
          other.flightId == this.flightId &&
          other.travelDate == this.travelDate);
}

class ReservationsCompanion extends UpdateCompanion<Reservation> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> customerId;
  final Value<int> flightId;
  final Value<String> travelDate;
  const ReservationsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.customerId = const Value.absent(),
    this.flightId = const Value.absent(),
    this.travelDate = const Value.absent(),
  });
  ReservationsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int customerId,
    required int flightId,
    required String travelDate,
  }) : name = Value(name),
       customerId = Value(customerId),
       flightId = Value(flightId),
       travelDate = Value(travelDate);
  static Insertable<Reservation> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? customerId,
    Expression<int>? flightId,
    Expression<String>? travelDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (customerId != null) 'customer_id': customerId,
      if (flightId != null) 'flight_id': flightId,
      if (travelDate != null) 'travel_date': travelDate,
    });
  }

  ReservationsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? customerId,
    Value<int>? flightId,
    Value<String>? travelDate,
  }) {
    return ReservationsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      customerId: customerId ?? this.customerId,
      flightId: flightId ?? this.flightId,
      travelDate: travelDate ?? this.travelDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<int>(customerId.value);
    }
    if (flightId.present) {
      map['flight_id'] = Variable<int>(flightId.value);
    }
    if (travelDate.present) {
      map['travel_date'] = Variable<String>(travelDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReservationsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('customerId: $customerId, ')
          ..write('flightId: $flightId, ')
          ..write('travelDate: $travelDate')
          ..write(')'))
        .toString();
  }
}

abstract class _$ReservationDatabase extends GeneratedDatabase {
  _$ReservationDatabase(QueryExecutor e) : super(e);
  $ReservationDatabaseManager get managers => $ReservationDatabaseManager(this);
  late final Reservations reservations = Reservations(this);
  Future<int> saveReservation(
    String name,
    int customerId,
    int flightId,
    String travelDate,
  ) {
    return customInsert(
      'INSERT INTO reservations (name, customer_id, flight_id, travel_date) VALUES (?1, ?2, ?3, ?4)',
      variables: [
        Variable<String>(name),
        Variable<int>(customerId),
        Variable<int>(flightId),
        Variable<String>(travelDate),
      ],
      updates: {this.reservations},
    );
  }

  Selectable<Reservation> getAllReservations() {
    return customSelect(
      'SELECT * FROM reservations ORDER BY travel_date',
      variables: [],
      readsFrom: {this.reservations},
    ).asyncMap(this.reservations.mapFromRow);
  }

  Future<int> updateReservation(
    String name,
    int customerId,
    int flightId,
    String travelDate,
    int id,
  ) {
    return customUpdate(
      'UPDATE reservations SET name = ?1, customer_id = ?2, flight_id = ?3, travel_date = ?4 WHERE id = ?5',
      variables: [
        Variable<String>(name),
        Variable<int>(customerId),
        Variable<int>(flightId),
        Variable<String>(travelDate),
        Variable<int>(id),
      ],
      updates: {this.reservations},
      updateKind: UpdateKind.update,
    );
  }

  Future<int> deleteReservation(int id) {
    return customUpdate(
      'DELETE FROM reservations WHERE id = ?1',
      variables: [Variable<int>(id)],
      updates: {this.reservations},
      updateKind: UpdateKind.delete,
    );
  }

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [reservations];
}

typedef $ReservationsCreateCompanionBuilder = ReservationsCompanion Function({
  Value<int> id,
  required String name,
  required int customerId,
  required int flightId,
  required String travelDate,
});
typedef $ReservationsUpdateCompanionBuilder = ReservationsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> customerId,
  Value<int> flightId,
  Value<String> travelDate,
});

class $ReservationsFilterComposer
    extends Composer<_$ReservationDatabase, Reservations> {
  $ReservationsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get flightId => $composableBuilder(
    column: $table.flightId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get travelDate => $composableBuilder(
    column: $table.travelDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $ReservationsOrderingComposer
    extends Composer<_$ReservationDatabase, Reservations> {
  $ReservationsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get flightId => $composableBuilder(
    column: $table.flightId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get travelDate => $composableBuilder(
    column: $table.travelDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ReservationsAnnotationComposer
    extends Composer<_$ReservationDatabase, Reservations> {
  $ReservationsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get flightId =>
      $composableBuilder(column: $table.flightId, builder: (column) => column);

  GeneratedColumn<String> get travelDate => $composableBuilder(
    column: $table.travelDate,
    builder: (column) => column,
  );
}

class $ReservationsTableManager
    extends
        RootTableManager<
          _$ReservationDatabase,
          Reservations,
          Reservation,
          $ReservationsFilterComposer,
          $ReservationsOrderingComposer,
          $ReservationsAnnotationComposer,
          $ReservationsCreateCompanionBuilder,
          $ReservationsUpdateCompanionBuilder,
          (
            Reservation,
            BaseReferences<_$ReservationDatabase, Reservations, Reservation>,
          ),
          Reservation,
          PrefetchHooks Function()
        > {
  $ReservationsTableManager(_$ReservationDatabase db, Reservations table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ReservationsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ReservationsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ReservationsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> customerId = const Value.absent(),
                Value<int> flightId = const Value.absent(),
                Value<String> travelDate = const Value.absent(),
              }) => ReservationsCompanion(
                id: id,
                name: name,
                customerId: customerId,
                flightId: flightId,
                travelDate: travelDate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int customerId,
                required int flightId,
                required String travelDate,
              }) => ReservationsCompanion.insert(
                id: id,
                name: name,
                customerId: customerId,
                flightId: flightId,
                travelDate: travelDate,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Reservations, Reservation>(table),
                  BaseReferences<
                    _$ReservationDatabase,
                    Reservations,
                    Reservation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $ReservationsProcessedTableManager =
    ProcessedTableManager<
      _$ReservationDatabase,
      Reservations,
      Reservation,
      $ReservationsFilterComposer,
      $ReservationsOrderingComposer,
      $ReservationsAnnotationComposer,
      $ReservationsCreateCompanionBuilder,
      $ReservationsUpdateCompanionBuilder,
      (
        Reservation,
        BaseReferences<_$ReservationDatabase, Reservations, Reservation>,
      ),
      Reservation,
      PrefetchHooks Function()
    >;

class $ReservationDatabaseManager {
  final _$ReservationDatabase _db;
  $ReservationDatabaseManager(this._db);
  $ReservationsTableManager get reservations =>
      $ReservationsTableManager(_db, _db.reservations);
}
