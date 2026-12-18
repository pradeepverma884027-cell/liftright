/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:liftright_server/src/generated/protocol.dart' as _ivmjk2jy;
import 'package:serverpod/serverpod.dart' as _is;

/// Calibration used by sessions (PRD §09). Client generates clientId.
abstract class CalibrationProfile
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  CalibrationProfile._({
    this.id,
    required this.clientId,
    required this.ownerId,
    this.sensorPairId,
    required this.thoraxBias,
    required this.pelvisBias,
    required this.thoraxMount,
    required this.pelvisMount,
    required this.thoraxGyroNoiseDps,
    required this.pelvisGyroNoiseDps,
    required this.headingResolved,
    required this.createdAt,
  });

  factory CalibrationProfile({
    int? id,
    required _is.UuidValue clientId,
    required String ownerId,
    int? sensorPairId,
    required List<double> thoraxBias,
    required List<double> pelvisBias,
    required List<double> thoraxMount,
    required List<double> pelvisMount,
    required double thoraxGyroNoiseDps,
    required double pelvisGyroNoiseDps,
    required bool headingResolved,
    required DateTime createdAt,
  }) = _CalibrationProfileImpl;

  factory CalibrationProfile.fromJson(Map<String, dynamic> jsonSerialization) {
    return CalibrationProfile(
      id: jsonSerialization['id'] as int?,
      clientId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['clientId'],
      ),
      ownerId: jsonSerialization['ownerId'] as String,
      sensorPairId: jsonSerialization['sensorPairId'] as int?,
      thoraxBias: _ivmjk2jy.Protocol().deserialize<List<double>>(
        jsonSerialization['thoraxBias'],
      ),
      pelvisBias: _ivmjk2jy.Protocol().deserialize<List<double>>(
        jsonSerialization['pelvisBias'],
      ),
      thoraxMount: _ivmjk2jy.Protocol().deserialize<List<double>>(
        jsonSerialization['thoraxMount'],
      ),
      pelvisMount: _ivmjk2jy.Protocol().deserialize<List<double>>(
        jsonSerialization['pelvisMount'],
      ),
      thoraxGyroNoiseDps: (jsonSerialization['thoraxGyroNoiseDps'] as num)
          .toDouble(),
      pelvisGyroNoiseDps: (jsonSerialization['pelvisGyroNoiseDps'] as num)
          .toDouble(),
      headingResolved: _is.BoolJsonExtension.fromJson(
        jsonSerialization['headingResolved'],
      ),
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = CalibrationProfileTable();

  static const db = CalibrationProfileRepository._();

  @override
  int? id;

  _is.UuidValue clientId;

  String ownerId;

  int? sensorPairId;

  List<double> thoraxBias;

  List<double> pelvisBias;

  List<double> thoraxMount;

  List<double> pelvisMount;

  double thoraxGyroNoiseDps;

  double pelvisGyroNoiseDps;

  bool headingResolved;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [CalibrationProfile]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  CalibrationProfile copyWith({
    int? id,
    _is.UuidValue? clientId,
    String? ownerId,
    int? sensorPairId,
    List<double>? thoraxBias,
    List<double>? pelvisBias,
    List<double>? thoraxMount,
    List<double>? pelvisMount,
    double? thoraxGyroNoiseDps,
    double? pelvisGyroNoiseDps,
    bool? headingResolved,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CalibrationProfile',
      if (id != null) 'id': id,
      'clientId': clientId.toJson(),
      'ownerId': ownerId,
      if (sensorPairId != null) 'sensorPairId': sensorPairId,
      'thoraxBias': thoraxBias.toJson(),
      'pelvisBias': pelvisBias.toJson(),
      'thoraxMount': thoraxMount.toJson(),
      'pelvisMount': pelvisMount.toJson(),
      'thoraxGyroNoiseDps': thoraxGyroNoiseDps,
      'pelvisGyroNoiseDps': pelvisGyroNoiseDps,
      'headingResolved': headingResolved,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CalibrationProfile',
      if (id != null) 'id': id,
      'clientId': clientId.toJson(),
      'ownerId': ownerId,
      if (sensorPairId != null) 'sensorPairId': sensorPairId,
      'thoraxBias': thoraxBias.toJson(),
      'pelvisBias': pelvisBias.toJson(),
      'thoraxMount': thoraxMount.toJson(),
      'pelvisMount': pelvisMount.toJson(),
      'thoraxGyroNoiseDps': thoraxGyroNoiseDps,
      'pelvisGyroNoiseDps': pelvisGyroNoiseDps,
      'headingResolved': headingResolved,
      'createdAt': createdAt.toJson(),
    };
  }

  static CalibrationProfileInclude include() {
    return CalibrationProfileInclude._();
  }

  static CalibrationProfileIncludeList includeList({
    _is.WhereExpressionBuilder<CalibrationProfileTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CalibrationProfileTable>? orderBy,
    _is.OrderByListBuilder<CalibrationProfileTable>? orderByList,
    CalibrationProfileInclude? include,
  }) {
    return CalibrationProfileIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CalibrationProfile.t),
      orderByList: orderByList?.call(CalibrationProfile.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CalibrationProfileImpl extends CalibrationProfile {
  _CalibrationProfileImpl({
    int? id,
    required _is.UuidValue clientId,
    required String ownerId,
    int? sensorPairId,
    required List<double> thoraxBias,
    required List<double> pelvisBias,
    required List<double> thoraxMount,
    required List<double> pelvisMount,
    required double thoraxGyroNoiseDps,
    required double pelvisGyroNoiseDps,
    required bool headingResolved,
    required DateTime createdAt,
  }) : super._(
         id: id,
         clientId: clientId,
         ownerId: ownerId,
         sensorPairId: sensorPairId,
         thoraxBias: thoraxBias,
         pelvisBias: pelvisBias,
         thoraxMount: thoraxMount,
         pelvisMount: pelvisMount,
         thoraxGyroNoiseDps: thoraxGyroNoiseDps,
         pelvisGyroNoiseDps: pelvisGyroNoiseDps,
         headingResolved: headingResolved,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [CalibrationProfile]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  CalibrationProfile copyWith({
    Object? id = _Undefined,
    _is.UuidValue? clientId,
    String? ownerId,
    Object? sensorPairId = _Undefined,
    List<double>? thoraxBias,
    List<double>? pelvisBias,
    List<double>? thoraxMount,
    List<double>? pelvisMount,
    double? thoraxGyroNoiseDps,
    double? pelvisGyroNoiseDps,
    bool? headingResolved,
    DateTime? createdAt,
  }) {
    return CalibrationProfile(
      id: id is int? ? id : this.id,
      clientId: clientId ?? this.clientId,
      ownerId: ownerId ?? this.ownerId,
      sensorPairId: sensorPairId is int? ? sensorPairId : this.sensorPairId,
      thoraxBias: thoraxBias ?? this.thoraxBias.map((e0) => e0).toList(),
      pelvisBias: pelvisBias ?? this.pelvisBias.map((e0) => e0).toList(),
      thoraxMount: thoraxMount ?? this.thoraxMount.map((e0) => e0).toList(),
      pelvisMount: pelvisMount ?? this.pelvisMount.map((e0) => e0).toList(),
      thoraxGyroNoiseDps: thoraxGyroNoiseDps ?? this.thoraxGyroNoiseDps,
      pelvisGyroNoiseDps: pelvisGyroNoiseDps ?? this.pelvisGyroNoiseDps,
      headingResolved: headingResolved ?? this.headingResolved,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class CalibrationProfileUpdateTable
    extends _is.UpdateTable<CalibrationProfileTable> {
  CalibrationProfileUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> clientId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.clientId,
        value,
      );

  _is.ColumnValue<String, String> ownerId(String value) => _is.ColumnValue(
    table.ownerId,
    value,
  );

  _is.ColumnValue<int, int> sensorPairId(int? value) => _is.ColumnValue(
    table.sensorPairId,
    value,
  );

  _is.ColumnValue<List<double>, List<double>> thoraxBias(List<double> value) =>
      _is.ColumnValue(
        table.thoraxBias,
        value,
      );

  _is.ColumnValue<List<double>, List<double>> pelvisBias(List<double> value) =>
      _is.ColumnValue(
        table.pelvisBias,
        value,
      );

  _is.ColumnValue<List<double>, List<double>> thoraxMount(List<double> value) =>
      _is.ColumnValue(
        table.thoraxMount,
        value,
      );

  _is.ColumnValue<List<double>, List<double>> pelvisMount(List<double> value) =>
      _is.ColumnValue(
        table.pelvisMount,
        value,
      );

  _is.ColumnValue<double, double> thoraxGyroNoiseDps(double value) =>
      _is.ColumnValue(
        table.thoraxGyroNoiseDps,
        value,
      );

  _is.ColumnValue<double, double> pelvisGyroNoiseDps(double value) =>
      _is.ColumnValue(
        table.pelvisGyroNoiseDps,
        value,
      );

  _is.ColumnValue<bool, bool> headingResolved(bool value) => _is.ColumnValue(
    table.headingResolved,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class CalibrationProfileTable extends _is.Table<int?> {
  CalibrationProfileTable({super.tableRelation})
    : super(tableName: 'calibration_profile') {
    updateTable = CalibrationProfileUpdateTable(this);
    clientId = _is.ColumnUuid(
      'clientId',
      this,
    );
    ownerId = _is.ColumnString(
      'ownerId',
      this,
    );
    sensorPairId = _is.ColumnInt(
      'sensorPairId',
      this,
    );
    thoraxBias = _is.ColumnSerializable<List<double>>(
      'thoraxBias',
      this,
    );
    pelvisBias = _is.ColumnSerializable<List<double>>(
      'pelvisBias',
      this,
    );
    thoraxMount = _is.ColumnSerializable<List<double>>(
      'thoraxMount',
      this,
    );
    pelvisMount = _is.ColumnSerializable<List<double>>(
      'pelvisMount',
      this,
    );
    thoraxGyroNoiseDps = _is.ColumnDouble(
      'thoraxGyroNoiseDps',
      this,
    );
    pelvisGyroNoiseDps = _is.ColumnDouble(
      'pelvisGyroNoiseDps',
      this,
    );
    headingResolved = _is.ColumnBool(
      'headingResolved',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final CalibrationProfileUpdateTable updateTable;

  late final _is.ColumnUuid clientId;

  late final _is.ColumnString ownerId;

  late final _is.ColumnInt sensorPairId;

  late final _is.ColumnSerializable<List<double>> thoraxBias;

  late final _is.ColumnSerializable<List<double>> pelvisBias;

  late final _is.ColumnSerializable<List<double>> thoraxMount;

  late final _is.ColumnSerializable<List<double>> pelvisMount;

  late final _is.ColumnDouble thoraxGyroNoiseDps;

  late final _is.ColumnDouble pelvisGyroNoiseDps;

  late final _is.ColumnBool headingResolved;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    clientId,
    ownerId,
    sensorPairId,
    thoraxBias,
    pelvisBias,
    thoraxMount,
    pelvisMount,
    thoraxGyroNoiseDps,
    pelvisGyroNoiseDps,
    headingResolved,
    createdAt,
  ];
}

class CalibrationProfileInclude extends _is.IncludeObject {
  CalibrationProfileInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => CalibrationProfile.t;
}

class CalibrationProfileIncludeList extends _is.IncludeList {
  CalibrationProfileIncludeList._({
    _is.WhereExpressionBuilder<CalibrationProfileTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CalibrationProfile.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => CalibrationProfile.t;
}

class CalibrationProfileRepository {
  const CalibrationProfileRepository._();

  /// Returns a list of [CalibrationProfile]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<CalibrationProfile>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CalibrationProfileTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CalibrationProfileTable>? orderBy,
    _is.OrderByListBuilder<CalibrationProfileTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<CalibrationProfile>(
      where: where?.call(CalibrationProfile.t),
      orderBy: orderBy?.call(CalibrationProfile.t),
      orderByList: orderByList?.call(CalibrationProfile.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [CalibrationProfile]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `CalibrationProfile.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<CalibrationProfile>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CalibrationProfileTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CalibrationProfileTable>? orderBy,
    _is.OrderByListBuilder<CalibrationProfileTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<CalibrationProfile>(
      where: where?.call(CalibrationProfile.t),
      orderBy: orderBy?.call(CalibrationProfile.t),
      orderByList: orderByList?.call(CalibrationProfile.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [CalibrationProfile] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<CalibrationProfile?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CalibrationProfileTable>? where,
    int? offset,
    _is.OrderByBuilder<CalibrationProfileTable>? orderBy,
    _is.OrderByListBuilder<CalibrationProfileTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<CalibrationProfile>(
      where: where?.call(CalibrationProfile.t),
      orderBy: orderBy?.call(CalibrationProfile.t),
      orderByList: orderByList?.call(CalibrationProfile.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [CalibrationProfile] by its [id] or null if no such row exists.
  Future<CalibrationProfile?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<CalibrationProfile>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [CalibrationProfile]s in the list and returns the inserted rows.
  ///
  /// The returned [CalibrationProfile]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CalibrationProfile>> insert(
    _is.DatabaseSession session,
    List<CalibrationProfile> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<CalibrationProfile>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [CalibrationProfile] and returns the inserted row.
  ///
  /// The returned [CalibrationProfile] will have its `id` field set.
  Future<CalibrationProfile> insertRow(
    _is.DatabaseSession session,
    CalibrationProfile row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<CalibrationProfile>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [CalibrationProfile]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [CalibrationProfile]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CalibrationProfile>> upsert(
    _is.DatabaseSession session,
    List<CalibrationProfile> rows, {
    required _is.ColumnSelections<CalibrationProfileTable> conflictColumns,
    _is.ColumnSelections<CalibrationProfileTable>? updateColumns,
    _is.WhereExpressionBuilder<CalibrationProfileTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<CalibrationProfile>(
      rows,
      conflictColumns: conflictColumns(CalibrationProfile.t),
      updateColumns: updateColumns?.call(CalibrationProfile.t),
      updateWhere: updateWhere?.call(CalibrationProfile.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [CalibrationProfile] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [CalibrationProfile] will have its `id` field set.
  Future<CalibrationProfile?> upsertRow(
    _is.DatabaseSession session,
    CalibrationProfile row, {
    required _is.ColumnSelections<CalibrationProfileTable> conflictColumns,
    _is.ColumnSelections<CalibrationProfileTable>? updateColumns,
    _is.WhereExpressionBuilder<CalibrationProfileTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<CalibrationProfile>(
      row,
      conflictColumns: conflictColumns(CalibrationProfile.t),
      updateColumns: updateColumns?.call(CalibrationProfile.t),
      updateWhere: updateWhere?.call(CalibrationProfile.t),
      transaction: transaction,
    );
  }

  /// Updates all [CalibrationProfile]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CalibrationProfile>> update(
    _is.DatabaseSession session,
    List<CalibrationProfile> rows, {
    _is.ColumnSelections<CalibrationProfileTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<CalibrationProfile>(
      rows,
      columns: columns?.call(CalibrationProfile.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [CalibrationProfile]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CalibrationProfile> updateRow(
    _is.DatabaseSession session,
    CalibrationProfile row, {
    _is.ColumnSelections<CalibrationProfileTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<CalibrationProfile>(
      row,
      columns: columns?.call(CalibrationProfile.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CalibrationProfile] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CalibrationProfile?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<CalibrationProfileUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<CalibrationProfile>(
      id,
      columnValues: columnValues(CalibrationProfile.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CalibrationProfile]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CalibrationProfile>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<CalibrationProfileUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<CalibrationProfileTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CalibrationProfileTable>? orderBy,
    _is.OrderByListBuilder<CalibrationProfileTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<CalibrationProfile>(
      columnValues: columnValues(CalibrationProfile.t.updateTable),
      where: where(CalibrationProfile.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CalibrationProfile.t),
      orderByList: orderByList?.call(CalibrationProfile.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [CalibrationProfile]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CalibrationProfile>> delete(
    _is.DatabaseSession session,
    List<CalibrationProfile> rows, {
    _is.OrderByBuilder<CalibrationProfileTable>? orderBy,
    _is.OrderByListBuilder<CalibrationProfileTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<CalibrationProfile>(
      rows,
      orderBy: orderBy?.call(CalibrationProfile.t),
      orderByList: orderByList?.call(CalibrationProfile.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [CalibrationProfile].
  Future<CalibrationProfile> deleteRow(
    _is.DatabaseSession session,
    CalibrationProfile row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CalibrationProfile>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CalibrationProfile>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CalibrationProfileTable> where,
    _is.OrderByBuilder<CalibrationProfileTable>? orderBy,
    _is.OrderByListBuilder<CalibrationProfileTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<CalibrationProfile>(
      where: where(CalibrationProfile.t),
      orderBy: orderBy?.call(CalibrationProfile.t),
      orderByList: orderByList?.call(CalibrationProfile.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CalibrationProfileTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<CalibrationProfile>(
      where: where?.call(CalibrationProfile.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [CalibrationProfile] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CalibrationProfileTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CalibrationProfile>(
      where: where(CalibrationProfile.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
