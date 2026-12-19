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
import 'package:serverpod/serverpod.dart' as _is;

/// Camera calibration (neutral standing reference). Geometry only: no image
/// or keypoints are uploaded. Client generates clientId.
abstract class CalibrationProfile
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  CalibrationProfile._({
    this.id,
    required this.clientId,
    required this.ownerId,
    required this.view,
    required this.facing,
    required this.uprightDeg,
    required this.shoulderTorsoRatio,
    required this.hipTorsoRatio,
    required this.twistOffsetDeg,
    required this.meanLikelihood,
    required this.createdAt,
  });

  factory CalibrationProfile({
    int? id,
    required _is.UuidValue clientId,
    required String ownerId,
    required String view,
    required int facing,
    required double uprightDeg,
    required double shoulderTorsoRatio,
    required double hipTorsoRatio,
    required double twistOffsetDeg,
    required double meanLikelihood,
    required DateTime createdAt,
  }) = _CalibrationProfileImpl;

  factory CalibrationProfile.fromJson(Map<String, dynamic> jsonSerialization) {
    return CalibrationProfile(
      id: jsonSerialization['id'] as int?,
      clientId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['clientId'],
      ),
      ownerId: jsonSerialization['ownerId'] as String,
      view: jsonSerialization['view'] as String,
      facing: jsonSerialization['facing'] as int,
      uprightDeg: (jsonSerialization['uprightDeg'] as num).toDouble(),
      shoulderTorsoRatio: (jsonSerialization['shoulderTorsoRatio'] as num)
          .toDouble(),
      hipTorsoRatio: (jsonSerialization['hipTorsoRatio'] as num).toDouble(),
      twistOffsetDeg: (jsonSerialization['twistOffsetDeg'] as num).toDouble(),
      meanLikelihood: (jsonSerialization['meanLikelihood'] as num).toDouble(),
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

  /// side | front
  String view;

  /// +1 lifter faces image-right, -1 image-left (side view)
  int facing;

  double uprightDeg;

  double shoulderTorsoRatio;

  double hipTorsoRatio;

  double twistOffsetDeg;

  double meanLikelihood;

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
    String? view,
    int? facing,
    double? uprightDeg,
    double? shoulderTorsoRatio,
    double? hipTorsoRatio,
    double? twistOffsetDeg,
    double? meanLikelihood,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CalibrationProfile',
      if (id != null) 'id': id,
      'clientId': clientId.toJson(),
      'ownerId': ownerId,
      'view': view,
      'facing': facing,
      'uprightDeg': uprightDeg,
      'shoulderTorsoRatio': shoulderTorsoRatio,
      'hipTorsoRatio': hipTorsoRatio,
      'twistOffsetDeg': twistOffsetDeg,
      'meanLikelihood': meanLikelihood,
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
      'view': view,
      'facing': facing,
      'uprightDeg': uprightDeg,
      'shoulderTorsoRatio': shoulderTorsoRatio,
      'hipTorsoRatio': hipTorsoRatio,
      'twistOffsetDeg': twistOffsetDeg,
      'meanLikelihood': meanLikelihood,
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
    required String view,
    required int facing,
    required double uprightDeg,
    required double shoulderTorsoRatio,
    required double hipTorsoRatio,
    required double twistOffsetDeg,
    required double meanLikelihood,
    required DateTime createdAt,
  }) : super._(
         id: id,
         clientId: clientId,
         ownerId: ownerId,
         view: view,
         facing: facing,
         uprightDeg: uprightDeg,
         shoulderTorsoRatio: shoulderTorsoRatio,
         hipTorsoRatio: hipTorsoRatio,
         twistOffsetDeg: twistOffsetDeg,
         meanLikelihood: meanLikelihood,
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
    String? view,
    int? facing,
    double? uprightDeg,
    double? shoulderTorsoRatio,
    double? hipTorsoRatio,
    double? twistOffsetDeg,
    double? meanLikelihood,
    DateTime? createdAt,
  }) {
    return CalibrationProfile(
      id: id is int? ? id : this.id,
      clientId: clientId ?? this.clientId,
      ownerId: ownerId ?? this.ownerId,
      view: view ?? this.view,
      facing: facing ?? this.facing,
      uprightDeg: uprightDeg ?? this.uprightDeg,
      shoulderTorsoRatio: shoulderTorsoRatio ?? this.shoulderTorsoRatio,
      hipTorsoRatio: hipTorsoRatio ?? this.hipTorsoRatio,
      twistOffsetDeg: twistOffsetDeg ?? this.twistOffsetDeg,
      meanLikelihood: meanLikelihood ?? this.meanLikelihood,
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

  _is.ColumnValue<String, String> view(String value) => _is.ColumnValue(
    table.view,
    value,
  );

  _is.ColumnValue<int, int> facing(int value) => _is.ColumnValue(
    table.facing,
    value,
  );

  _is.ColumnValue<double, double> uprightDeg(double value) => _is.ColumnValue(
    table.uprightDeg,
    value,
  );

  _is.ColumnValue<double, double> shoulderTorsoRatio(double value) =>
      _is.ColumnValue(
        table.shoulderTorsoRatio,
        value,
      );

  _is.ColumnValue<double, double> hipTorsoRatio(double value) =>
      _is.ColumnValue(
        table.hipTorsoRatio,
        value,
      );

  _is.ColumnValue<double, double> twistOffsetDeg(double value) =>
      _is.ColumnValue(
        table.twistOffsetDeg,
        value,
      );

  _is.ColumnValue<double, double> meanLikelihood(double value) =>
      _is.ColumnValue(
        table.meanLikelihood,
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
    view = _is.ColumnString(
      'view',
      this,
    );
    facing = _is.ColumnInt(
      'facing',
      this,
    );
    uprightDeg = _is.ColumnDouble(
      'uprightDeg',
      this,
    );
    shoulderTorsoRatio = _is.ColumnDouble(
      'shoulderTorsoRatio',
      this,
    );
    hipTorsoRatio = _is.ColumnDouble(
      'hipTorsoRatio',
      this,
    );
    twistOffsetDeg = _is.ColumnDouble(
      'twistOffsetDeg',
      this,
    );
    meanLikelihood = _is.ColumnDouble(
      'meanLikelihood',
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

  /// side | front
  late final _is.ColumnString view;

  /// +1 lifter faces image-right, -1 image-left (side view)
  late final _is.ColumnInt facing;

  late final _is.ColumnDouble uprightDeg;

  late final _is.ColumnDouble shoulderTorsoRatio;

  late final _is.ColumnDouble hipTorsoRatio;

  late final _is.ColumnDouble twistOffsetDeg;

  late final _is.ColumnDouble meanLikelihood;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    clientId,
    ownerId,
    view,
    facing,
    uprightDeg,
    shoulderTorsoRatio,
    hipTorsoRatio,
    twistOffsetDeg,
    meanLikelihood,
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
