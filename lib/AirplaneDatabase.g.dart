// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'AirplaneDatabase.dart';

// ignore_for_file: type=lint
class Airplanes extends Table with TableInfo<Airplanes, Airplane> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Airplanes(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _airplaneTypeMeta = const VerificationMeta(
    'airplaneType',
  );
  late final GeneratedColumn<String> airplaneType = GeneratedColumn<String>(
    'airplane_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _passengersMeta = const VerificationMeta(
    'passengers',
  );
  late final GeneratedColumn<int> passengers = GeneratedColumn<int>(
    'passengers',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _maxSpeedKmhMeta = const VerificationMeta(
    'maxSpeedKmh',
  );
  late final GeneratedColumn<int> maxSpeedKmh = GeneratedColumn<int>(
    'max_speed_kmh',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _rangeKmMeta = const VerificationMeta(
    'rangeKm',
  );
  late final GeneratedColumn<int> rangeKm = GeneratedColumn<int>(
    'range_km',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    airplaneType,
    passengers,
    maxSpeedKmh,
    rangeKm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'airplanes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Airplane> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('airplane_type')) {
      context.handle(
        _airplaneTypeMeta,
        airplaneType.isAcceptableOrUnknown(
          data['airplane_type']!,
          _airplaneTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_airplaneTypeMeta);
    }
    if (data.containsKey('passengers')) {
      context.handle(
        _passengersMeta,
        passengers.isAcceptableOrUnknown(data['passengers']!, _passengersMeta),
      );
    } else if (isInserting) {
      context.missing(_passengersMeta);
    }
    if (data.containsKey('max_speed_kmh')) {
      context.handle(
        _maxSpeedKmhMeta,
        maxSpeedKmh.isAcceptableOrUnknown(
          data['max_speed_kmh']!,
          _maxSpeedKmhMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_maxSpeedKmhMeta);
    }
    if (data.containsKey('range_km')) {
      context.handle(
        _rangeKmMeta,
        rangeKm.isAcceptableOrUnknown(data['range_km']!, _rangeKmMeta),
      );
    } else if (isInserting) {
      context.missing(_rangeKmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Airplane map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Airplane(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      airplaneType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}airplane_type'],
      )!,
      passengers: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}passengers'],
      )!,
      maxSpeedKmh: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_speed_kmh'],
      )!,
      rangeKm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}range_km'],
      )!,
    );
  }

  @override
  Airplanes createAlias(String alias) {
    return Airplanes(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Airplane extends DataClass implements Insertable<Airplane> {
  final int id;
  final String airplaneType;
  final int passengers;
  final int maxSpeedKmh;
  final int rangeKm;
  const Airplane({
    required this.id,
    required this.airplaneType,
    required this.passengers,
    required this.maxSpeedKmh,
    required this.rangeKm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['airplane_type'] = Variable<String>(airplaneType);
    map['passengers'] = Variable<int>(passengers);
    map['max_speed_kmh'] = Variable<int>(maxSpeedKmh);
    map['range_km'] = Variable<int>(rangeKm);
    return map;
  }

  AirplanesCompanion toCompanion(bool nullToAbsent) {
    return AirplanesCompanion(
      id: Value(id),
      airplaneType: Value(airplaneType),
      passengers: Value(passengers),
      maxSpeedKmh: Value(maxSpeedKmh),
      rangeKm: Value(rangeKm),
    );
  }

  factory Airplane.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Airplane(
      id: serializer.fromJson<int>(json['id']),
      airplaneType: serializer.fromJson<String>(json['airplane_type']),
      passengers: serializer.fromJson<int>(json['passengers']),
      maxSpeedKmh: serializer.fromJson<int>(json['max_speed_kmh']),
      rangeKm: serializer.fromJson<int>(json['range_km']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'airplane_type': serializer.toJson<String>(airplaneType),
      'passengers': serializer.toJson<int>(passengers),
      'max_speed_kmh': serializer.toJson<int>(maxSpeedKmh),
      'range_km': serializer.toJson<int>(rangeKm),
    };
  }

  Airplane copyWith({
    int? id,
    String? airplaneType,
    int? passengers,
    int? maxSpeedKmh,
    int? rangeKm,
  }) => Airplane(
    id: id ?? this.id,
    airplaneType: airplaneType ?? this.airplaneType,
    passengers: passengers ?? this.passengers,
    maxSpeedKmh: maxSpeedKmh ?? this.maxSpeedKmh,
    rangeKm: rangeKm ?? this.rangeKm,
  );
  Airplane copyWithCompanion(AirplanesCompanion data) {
    return Airplane(
      id: data.id.present ? data.id.value : this.id,
      airplaneType: data.airplaneType.present
          ? data.airplaneType.value
          : this.airplaneType,
      passengers: data.passengers.present
          ? data.passengers.value
          : this.passengers,
      maxSpeedKmh: data.maxSpeedKmh.present
          ? data.maxSpeedKmh.value
          : this.maxSpeedKmh,
      rangeKm: data.rangeKm.present ? data.rangeKm.value : this.rangeKm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Airplane(')
          ..write('id: $id, ')
          ..write('airplaneType: $airplaneType, ')
          ..write('passengers: $passengers, ')
          ..write('maxSpeedKmh: $maxSpeedKmh, ')
          ..write('rangeKm: $rangeKm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, airplaneType, passengers, maxSpeedKmh, rangeKm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Airplane &&
          other.id == this.id &&
          other.airplaneType == this.airplaneType &&
          other.passengers == this.passengers &&
          other.maxSpeedKmh == this.maxSpeedKmh &&
          other.rangeKm == this.rangeKm);
}

class AirplanesCompanion extends UpdateCompanion<Airplane> {
  final Value<int> id;
  final Value<String> airplaneType;
  final Value<int> passengers;
  final Value<int> maxSpeedKmh;
  final Value<int> rangeKm;
  const AirplanesCompanion({
    this.id = const Value.absent(),
    this.airplaneType = const Value.absent(),
    this.passengers = const Value.absent(),
    this.maxSpeedKmh = const Value.absent(),
    this.rangeKm = const Value.absent(),
  });
  AirplanesCompanion.insert({
    this.id = const Value.absent(),
    required String airplaneType,
    required int passengers,
    required int maxSpeedKmh,
    required int rangeKm,
  }) : airplaneType = Value(airplaneType),
       passengers = Value(passengers),
       maxSpeedKmh = Value(maxSpeedKmh),
       rangeKm = Value(rangeKm);
  static Insertable<Airplane> custom({
    Expression<int>? id,
    Expression<String>? airplaneType,
    Expression<int>? passengers,
    Expression<int>? maxSpeedKmh,
    Expression<int>? rangeKm,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (airplaneType != null) 'airplane_type': airplaneType,
      if (passengers != null) 'passengers': passengers,
      if (maxSpeedKmh != null) 'max_speed_kmh': maxSpeedKmh,
      if (rangeKm != null) 'range_km': rangeKm,
    });
  }

  AirplanesCompanion copyWith({
    Value<int>? id,
    Value<String>? airplaneType,
    Value<int>? passengers,
    Value<int>? maxSpeedKmh,
    Value<int>? rangeKm,
  }) {
    return AirplanesCompanion(
      id: id ?? this.id,
      airplaneType: airplaneType ?? this.airplaneType,
      passengers: passengers ?? this.passengers,
      maxSpeedKmh: maxSpeedKmh ?? this.maxSpeedKmh,
      rangeKm: rangeKm ?? this.rangeKm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (airplaneType.present) {
      map['airplane_type'] = Variable<String>(airplaneType.value);
    }
    if (passengers.present) {
      map['passengers'] = Variable<int>(passengers.value);
    }
    if (maxSpeedKmh.present) {
      map['max_speed_kmh'] = Variable<int>(maxSpeedKmh.value);
    }
    if (rangeKm.present) {
      map['range_km'] = Variable<int>(rangeKm.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AirplanesCompanion(')
          ..write('id: $id, ')
          ..write('airplaneType: $airplaneType, ')
          ..write('passengers: $passengers, ')
          ..write('maxSpeedKmh: $maxSpeedKmh, ')
          ..write('rangeKm: $rangeKm')
          ..write(')'))
        .toString();
  }
}

abstract class _$AirplaneDatabase extends GeneratedDatabase {
  _$AirplaneDatabase(QueryExecutor e) : super(e);
  $AirplaneDatabaseManager get managers => $AirplaneDatabaseManager(this);
  late final Airplanes airplanes = Airplanes(this);
  Selectable<Airplane> getAllAirplanes() {
    return customSelect(
      'SELECT * FROM airplanes',
      variables: [],
      readsFrom: {this.airplanes},
    ).asyncMap(this.airplanes.mapFromRow);
  }

  Future<int> saveAirplane(
    String airplaneType,
    int passengers,
    int maxSpeedKmh,
    int rangeKm,
  ) {
    return customInsert(
      'INSERT INTO airplanes (airplane_type, passengers, max_speed_kmh, range_km) VALUES (?1, ?2, ?3, ?4)',
      variables: [
        Variable<String>(airplaneType),
        Variable<int>(passengers),
        Variable<int>(maxSpeedKmh),
        Variable<int>(rangeKm),
      ],
      updates: {this.airplanes},
    );
  }

  Future<int> updateAirplane(
    String airplaneType,
    int passengers,
    int maxSpeedKmh,
    int rangeKm,
    int id,
  ) {
    return customUpdate(
      'UPDATE airplanes SET airplane_type = ?1, passengers = ?2, max_speed_kmh = ?3, range_km = ?4 WHERE id = ?5',
      variables: [
        Variable<String>(airplaneType),
        Variable<int>(passengers),
        Variable<int>(maxSpeedKmh),
        Variable<int>(rangeKm),
        Variable<int>(id),
      ],
      updates: {this.airplanes},
      updateKind: UpdateKind.update,
    );
  }

  Future<int> deleteAirplane(int id) {
    return customUpdate(
      'DELETE FROM airplanes WHERE id = ?1',
      variables: [Variable<int>(id)],
      updates: {this.airplanes},
      updateKind: UpdateKind.delete,
    );
  }

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [airplanes];
}

typedef $AirplanesCreateCompanionBuilder = AirplanesCompanion Function({
  Value<int> id,
  required String airplaneType,
  required int passengers,
  required int maxSpeedKmh,
  required int rangeKm,
});
typedef $AirplanesUpdateCompanionBuilder = AirplanesCompanion Function({
  Value<int> id,
  Value<String> airplaneType,
  Value<int> passengers,
  Value<int> maxSpeedKmh,
  Value<int> rangeKm,
});

class $AirplanesFilterComposer extends Composer<_$AirplaneDatabase, Airplanes> {
  $AirplanesFilterComposer({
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

  ColumnFilters<String> get airplaneType => $composableBuilder(
    column: $table.airplaneType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get passengers => $composableBuilder(
    column: $table.passengers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxSpeedKmh => $composableBuilder(
    column: $table.maxSpeedKmh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rangeKm => $composableBuilder(
    column: $table.rangeKm,
    builder: (column) => ColumnFilters(column),
  );
}

class $AirplanesOrderingComposer
    extends Composer<_$AirplaneDatabase, Airplanes> {
  $AirplanesOrderingComposer({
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

  ColumnOrderings<String> get airplaneType => $composableBuilder(
    column: $table.airplaneType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get passengers => $composableBuilder(
    column: $table.passengers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxSpeedKmh => $composableBuilder(
    column: $table.maxSpeedKmh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rangeKm => $composableBuilder(
    column: $table.rangeKm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AirplanesAnnotationComposer
    extends Composer<_$AirplaneDatabase, Airplanes> {
  $AirplanesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get airplaneType => $composableBuilder(
    column: $table.airplaneType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get passengers => $composableBuilder(
    column: $table.passengers,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxSpeedKmh => $composableBuilder(
    column: $table.maxSpeedKmh,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rangeKm =>
      $composableBuilder(column: $table.rangeKm, builder: (column) => column);
}

class $AirplanesTableManager
    extends
        RootTableManager<
          _$AirplaneDatabase,
          Airplanes,
          Airplane,
          $AirplanesFilterComposer,
          $AirplanesOrderingComposer,
          $AirplanesAnnotationComposer,
          $AirplanesCreateCompanionBuilder,
          $AirplanesUpdateCompanionBuilder,
          (Airplane, BaseReferences<_$AirplaneDatabase, Airplanes, Airplane>),
          Airplane,
          PrefetchHooks Function()
        > {
  $AirplanesTableManager(_$AirplaneDatabase db, Airplanes table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AirplanesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AirplanesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AirplanesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> airplaneType = const Value.absent(),
                Value<int> passengers = const Value.absent(),
                Value<int> maxSpeedKmh = const Value.absent(),
                Value<int> rangeKm = const Value.absent(),
              }) => AirplanesCompanion(
                id: id,
                airplaneType: airplaneType,
                passengers: passengers,
                maxSpeedKmh: maxSpeedKmh,
                rangeKm: rangeKm,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String airplaneType,
                required int passengers,
                required int maxSpeedKmh,
                required int rangeKm,
              }) => AirplanesCompanion.insert(
                id: id,
                airplaneType: airplaneType,
                passengers: passengers,
                maxSpeedKmh: maxSpeedKmh,
                rangeKm: rangeKm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Airplanes, Airplane>(table),
                  BaseReferences<_$AirplaneDatabase, Airplanes, Airplane>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $AirplanesProcessedTableManager =
    ProcessedTableManager<
      _$AirplaneDatabase,
      Airplanes,
      Airplane,
      $AirplanesFilterComposer,
      $AirplanesOrderingComposer,
      $AirplanesAnnotationComposer,
      $AirplanesCreateCompanionBuilder,
      $AirplanesUpdateCompanionBuilder,
      (Airplane, BaseReferences<_$AirplaneDatabase, Airplanes, Airplane>),
      Airplane,
      PrefetchHooks Function()
    >;

class $AirplaneDatabaseManager {
  final _$AirplaneDatabase _db;
  $AirplaneDatabaseManager(this._db);
  $AirplanesTableManager get airplanes =>
      $AirplanesTableManager(_db, _db.airplanes);
}
