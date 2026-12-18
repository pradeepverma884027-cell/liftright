/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_null_comparison

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:liftright_server/src/generated/protocol.dart' as _ivmjk2jy;
import 'package:serverpod/serverpod.dart' as _is;
import 'lift_session.dart' as _ik2vgyss;

abstract class RepRecord
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  RepRecord._({
    this.id,
    required this.liftSessionId,
    this.liftSession,
    required this.idx,
    required this.startMs,
    required this.durationMs,
    required this.peakInclination,
    required this.peakFlexion,
    required this.peakTwist,
    required this.peakLateral,
    required this.peakSpeed,
    required this.peakJerk,
    required this.flags,
  });

  factory RepRecord({
    int? id,
    required int liftSessionId,
    _ik2vgyss.LiftSession? liftSession,
    required int idx,
    required int startMs,
    required int durationMs,
    required double peakInclination,
    required double peakFlexion,
    required double peakTwist,
    required double peakLateral,
    required double peakSpeed,
    required double peakJerk,
    required List<String> flags,
  }) = _RepRecordImpl;

  factory RepRecord.fromJson(Map<String, dynamic> jsonSerialization) {
    return RepRecord(
      id: jsonSerialization['id'] as int?,
      liftSessionId: jsonSerialization['liftSessionId'] as int,
      liftSession: jsonSerialization['liftSession'] == null
          ? null
          : _ivmjk2jy.Protocol().deserialize<_ik2vgyss.LiftSession>(
              jsonSerialization['liftSession'],
            ),
      idx: jsonSerialization['idx'] as int,
      startMs: jsonSerialization['startMs'] as int,
      durationMs: jsonSerialization['durationMs'] as int,
      peakInclination: (jsonSerialization['peakInclination'] as num).toDouble(),
      peakFlexion: (jsonSerialization['peakFlexion'] as num).toDouble(),
      peakTwist: (jsonSerialization['peakTwist'] as num).toDouble(),
      peakLateral: (jsonSerialization['peakLateral'] as num).toDouble(),
      peakSpeed: (jsonSerialization['peakSpeed'] as num).toDouble(),
      peakJerk: (jsonSerialization['peakJerk'] as num).toDouble(),
      flags: _ivmjk2jy.Protocol().deserialize<List<String>>(
        jsonSerialization['flags'],
      ),
    );
  }

  static final t = RepRecordTable();

  static const db = RepRecordRepository._();

  @override
  int? id;

  int liftSessionId;

  _ik2vgyss.LiftSession? liftSession;

  int idx;

  int startMs;

  int durationMs;

  double peakInclination;

  double peakFlexion;

  double peakTwist;

  double peakLateral;

  double peakSpeed;

  double peakJerk;

  List<String> flags;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [RepRecord]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RepRecord copyWith({
    int? id,
    int? liftSessionId,
    _ik2vgyss.LiftSession? liftSession =
        const _UndefinedRepRecord$liftSession(),
    int? idx,
    int? startMs,
    int? durationMs,
    double? peakInclination,
    double? peakFlexion,
    double? peakTwist,
    double? peakLateral,
    double? peakSpeed,
    double? peakJerk,
    List<String>? flags,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RepRecord',
      if (id != null) 'id': id,
      'liftSessionId': liftSessionId,
      if (liftSession != null) 'liftSession': liftSession?.toJson(),
      'idx': idx,
      'startMs': startMs,
      'durationMs': durationMs,
      'peakInclination': peakInclination,
      'peakFlexion': peakFlexion,
      'peakTwist': peakTwist,
      'peakLateral': peakLateral,
      'peakSpeed': peakSpeed,
      'peakJerk': peakJerk,
      'flags': flags.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RepRecord',
      if (id != null) 'id': id,
      'liftSessionId': liftSessionId,
      if (liftSession != null) 'liftSession': liftSession?.toJsonForProtocol(),
      'idx': idx,
      'startMs': startMs,
      'durationMs': durationMs,
      'peakInclination': peakInclination,
      'peakFlexion': peakFlexion,
      'peakTwist': peakTwist,
      'peakLateral': peakLateral,
      'peakSpeed': peakSpeed,
      'peakJerk': peakJerk,
      'flags': flags.toJson(),
    };
  }

  static RepRecordInclude include({_ik2vgyss.LiftSessionInclude? liftSession}) {
    return RepRecordInclude._(liftSession: liftSession);
  }

  static RepRecordIncludeList includeList({
    _is.WhereExpressionBuilder<RepRecordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RepRecordTable>? orderBy,
    _is.OrderByListBuilder<RepRecordTable>? orderByList,
    RepRecordInclude? include,
  }) {
    return RepRecordIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RepRecord.t),
      orderByList: orderByList?.call(RepRecord.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedRepRecord$liftSession extends _is.UndefinedSentinel
    implements _ik2vgyss.LiftSession {
  const _UndefinedRepRecord$liftSession();
}

class _RepRecordImpl extends RepRecord {
  _RepRecordImpl({
    int? id,
    required int liftSessionId,
    _ik2vgyss.LiftSession? liftSession,
    required int idx,
    required int startMs,
    required int durationMs,
    required double peakInclination,
    required double peakFlexion,
    required double peakTwist,
    required double peakLateral,
    required double peakSpeed,
    required double peakJerk,
    required List<String> flags,
  }) : super._(
         id: id,
         liftSessionId: liftSessionId,
         liftSession: liftSession,
         idx: idx,
         startMs: startMs,
         durationMs: durationMs,
         peakInclination: peakInclination,
         peakFlexion: peakFlexion,
         peakTwist: peakTwist,
         peakLateral: peakLateral,
         peakSpeed: peakSpeed,
         peakJerk: peakJerk,
         flags: flags,
       );

  /// Returns a shallow copy of this [RepRecord]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RepRecord copyWith({
    Object? id = _Undefined,
    int? liftSessionId,
    _ik2vgyss.LiftSession? liftSession =
        const _UndefinedRepRecord$liftSession(),
    int? idx,
    int? startMs,
    int? durationMs,
    double? peakInclination,
    double? peakFlexion,
    double? peakTwist,
    double? peakLateral,
    double? peakSpeed,
    double? peakJerk,
    List<String>? flags,
  }) {
    return RepRecord(
      id: id is int? ? id : this.id,
      liftSessionId: liftSessionId ?? this.liftSessionId,
      liftSession: liftSession is _is.UndefinedSentinel
          ? this.liftSession?.copyWith()
          : liftSession,
      idx: idx ?? this.idx,
      startMs: startMs ?? this.startMs,
      durationMs: durationMs ?? this.durationMs,
      peakInclination: peakInclination ?? this.peakInclination,
      peakFlexion: peakFlexion ?? this.peakFlexion,
      peakTwist: peakTwist ?? this.peakTwist,
      peakLateral: peakLateral ?? this.peakLateral,
      peakSpeed: peakSpeed ?? this.peakSpeed,
      peakJerk: peakJerk ?? this.peakJerk,
      flags: flags ?? this.flags.map((e0) => e0).toList(),
    );
  }
}

class RepRecordUpdateTable extends _is.UpdateTable<RepRecordTable> {
  RepRecordUpdateTable(super.table);

  _is.ColumnValue<int, int> liftSessionId(int value) => _is.ColumnValue(
    table.liftSessionId,
    value,
  );

  _is.ColumnValue<int, int> idx(int value) => _is.ColumnValue(
    table.idx,
    value,
  );

  _is.ColumnValue<int, int> startMs(int value) => _is.ColumnValue(
    table.startMs,
    value,
  );

  _is.ColumnValue<int, int> durationMs(int value) => _is.ColumnValue(
    table.durationMs,
    value,
  );

  _is.ColumnValue<double, double> peakInclination(double value) =>
      _is.ColumnValue(
        table.peakInclination,
        value,
      );

  _is.ColumnValue<double, double> peakFlexion(double value) => _is.ColumnValue(
    table.peakFlexion,
    value,
  );

  _is.ColumnValue<double, double> peakTwist(double value) => _is.ColumnValue(
    table.peakTwist,
    value,
  );

  _is.ColumnValue<double, double> peakLateral(double value) => _is.ColumnValue(
    table.peakLateral,
    value,
  );

  _is.ColumnValue<double, double> peakSpeed(double value) => _is.ColumnValue(
    table.peakSpeed,
    value,
  );

  _is.ColumnValue<double, double> peakJerk(double value) => _is.ColumnValue(
    table.peakJerk,
    value,
  );

  _is.ColumnValue<List<String>, List<String>> flags(List<String> value) =>
      _is.ColumnValue(
        table.flags,
        value,
      );
}

class RepRecordTable extends _is.Table<int?> {
  RepRecordTable({super.tableRelation}) : super(tableName: 'rep_record') {
    updateTable = RepRecordUpdateTable(this);
    liftSessionId = _is.ColumnInt(
      'liftSessionId',
      this,
    );
    idx = _is.ColumnInt(
      'idx',
      this,
    );
    startMs = _is.ColumnInt(
      'startMs',
      this,
    );
    durationMs = _is.ColumnInt(
      'durationMs',
      this,
    );
    peakInclination = _is.ColumnDouble(
      'peakInclination',
      this,
    );
    peakFlexion = _is.ColumnDouble(
      'peakFlexion',
      this,
    );
    peakTwist = _is.ColumnDouble(
      'peakTwist',
      this,
    );
    peakLateral = _is.ColumnDouble(
      'peakLateral',
      this,
    );
    peakSpeed = _is.ColumnDouble(
      'peakSpeed',
      this,
    );
    peakJerk = _is.ColumnDouble(
      'peakJerk',
      this,
    );
    flags = _is.ColumnSerializable<List<String>>(
      'flags',
      this,
    );
  }

  late final RepRecordUpdateTable updateTable;

  late final _is.ColumnInt liftSessionId;

  _ik2vgyss.LiftSessionTable? _liftSession;

  late final _is.ColumnInt idx;

  late final _is.ColumnInt startMs;

  late final _is.ColumnInt durationMs;

  late final _is.ColumnDouble peakInclination;

  late final _is.ColumnDouble peakFlexion;

  late final _is.ColumnDouble peakTwist;

  late final _is.ColumnDouble peakLateral;

  late final _is.ColumnDouble peakSpeed;

  late final _is.ColumnDouble peakJerk;

  late final _is.ColumnSerializable<List<String>> flags;

  _ik2vgyss.LiftSessionTable get liftSession {
    if (_liftSession != null) return _liftSession!;
    _liftSession = _is.createRelationTable(
      relationFieldName: 'liftSession',
      field: RepRecord.t.liftSessionId,
      foreignField: _ik2vgyss.LiftSession.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _ik2vgyss.LiftSessionTable(tableRelation: foreignTableRelation),
    );
    return _liftSession!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    liftSessionId,
    idx,
    startMs,
    durationMs,
    peakInclination,
    peakFlexion,
    peakTwist,
    peakLateral,
    peakSpeed,
    peakJerk,
    flags,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'liftSession') {
      return liftSession;
    }
    return null;
  }
}

class RepRecordInclude extends _is.IncludeObject {
  RepRecordInclude._({_ik2vgyss.LiftSessionInclude? liftSession}) {
    _liftSession = liftSession;
  }

  _ik2vgyss.LiftSessionInclude? _liftSession;

  @override
  Map<String, _is.Include?> get includes => {'liftSession': _liftSession};

  @override
  _is.Table<int?> get table => RepRecord.t;
}

class RepRecordIncludeList extends _is.IncludeList {
  RepRecordIncludeList._({
    _is.WhereExpressionBuilder<RepRecordTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(RepRecord.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => RepRecord.t;
}

class RepRecordRepository {
  const RepRecordRepository._();

  final attachRow = const RepRecordAttachRowRepository._();

  /// Returns a list of [RepRecord]s matching the given query parameters.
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
  Future<List<RepRecord>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RepRecordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RepRecordTable>? orderBy,
    _is.OrderByListBuilder<RepRecordTable>? orderByList,
    _is.Transaction? transaction,
    RepRecordInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<RepRecord>(
      where: where?.call(RepRecord.t),
      orderBy: orderBy?.call(RepRecord.t),
      orderByList: orderByList?.call(RepRecord.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [RepRecord]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `RepRecord.t`.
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
  _ida.Stream<List<RepRecord>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RepRecordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RepRecordTable>? orderBy,
    _is.OrderByListBuilder<RepRecordTable>? orderByList,
    RepRecordInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<RepRecord>(
      where: where?.call(RepRecord.t),
      orderBy: orderBy?.call(RepRecord.t),
      orderByList: orderByList?.call(RepRecord.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [RepRecord] matching the given query parameters.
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
  Future<RepRecord?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RepRecordTable>? where,
    int? offset,
    _is.OrderByBuilder<RepRecordTable>? orderBy,
    _is.OrderByListBuilder<RepRecordTable>? orderByList,
    _is.Transaction? transaction,
    RepRecordInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<RepRecord>(
      where: where?.call(RepRecord.t),
      orderBy: orderBy?.call(RepRecord.t),
      orderByList: orderByList?.call(RepRecord.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [RepRecord] by its [id] or null if no such row exists.
  Future<RepRecord?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    RepRecordInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<RepRecord>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [RepRecord]s in the list and returns the inserted rows.
  ///
  /// The returned [RepRecord]s will have their `id` fields set.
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
  Future<List<RepRecord>> insert(
    _is.DatabaseSession session,
    List<RepRecord> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<RepRecord>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [RepRecord] and returns the inserted row.
  ///
  /// The returned [RepRecord] will have its `id` field set.
  Future<RepRecord> insertRow(
    _is.DatabaseSession session,
    RepRecord row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<RepRecord>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [RepRecord]s in the list and returns the resulting rows.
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
  /// The returned [RepRecord]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RepRecord>> upsert(
    _is.DatabaseSession session,
    List<RepRecord> rows, {
    required _is.ColumnSelections<RepRecordTable> conflictColumns,
    _is.ColumnSelections<RepRecordTable>? updateColumns,
    _is.WhereExpressionBuilder<RepRecordTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<RepRecord>(
      rows,
      conflictColumns: conflictColumns(RepRecord.t),
      updateColumns: updateColumns?.call(RepRecord.t),
      updateWhere: updateWhere?.call(RepRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [RepRecord] and returns the resulting row.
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
  /// The returned [RepRecord] will have its `id` field set.
  Future<RepRecord?> upsertRow(
    _is.DatabaseSession session,
    RepRecord row, {
    required _is.ColumnSelections<RepRecordTable> conflictColumns,
    _is.ColumnSelections<RepRecordTable>? updateColumns,
    _is.WhereExpressionBuilder<RepRecordTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<RepRecord>(
      row,
      conflictColumns: conflictColumns(RepRecord.t),
      updateColumns: updateColumns?.call(RepRecord.t),
      updateWhere: updateWhere?.call(RepRecord.t),
      transaction: transaction,
    );
  }

  /// Updates all [RepRecord]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RepRecord>> update(
    _is.DatabaseSession session,
    List<RepRecord> rows, {
    _is.ColumnSelections<RepRecordTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<RepRecord>(
      rows,
      columns: columns?.call(RepRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [RepRecord]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<RepRecord> updateRow(
    _is.DatabaseSession session,
    RepRecord row, {
    _is.ColumnSelections<RepRecordTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<RepRecord>(
      row,
      columns: columns?.call(RepRecord.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RepRecord] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<RepRecord?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<RepRecordUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<RepRecord>(
      id,
      columnValues: columnValues(RepRecord.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [RepRecord]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RepRecord>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RepRecordUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<RepRecordTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RepRecordTable>? orderBy,
    _is.OrderByListBuilder<RepRecordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<RepRecord>(
      columnValues: columnValues(RepRecord.t.updateTable),
      where: where(RepRecord.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RepRecord.t),
      orderByList: orderByList?.call(RepRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [RepRecord]s in the list and returns the deleted rows.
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
  Future<List<RepRecord>> delete(
    _is.DatabaseSession session,
    List<RepRecord> rows, {
    _is.OrderByBuilder<RepRecordTable>? orderBy,
    _is.OrderByListBuilder<RepRecordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<RepRecord>(
      rows,
      orderBy: orderBy?.call(RepRecord.t),
      orderByList: orderByList?.call(RepRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [RepRecord].
  Future<RepRecord> deleteRow(
    _is.DatabaseSession session,
    RepRecord row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<RepRecord>(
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
  Future<List<RepRecord>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RepRecordTable> where,
    _is.OrderByBuilder<RepRecordTable>? orderBy,
    _is.OrderByListBuilder<RepRecordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<RepRecord>(
      where: where(RepRecord.t),
      orderBy: orderBy?.call(RepRecord.t),
      orderByList: orderByList?.call(RepRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RepRecordTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<RepRecord>(
      where: where?.call(RepRecord.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [RepRecord] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RepRecordTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<RepRecord>(
      where: where(RepRecord.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class RepRecordAttachRowRepository {
  const RepRecordAttachRowRepository._();

  /// Creates a relation between the given [RepRecord] and [LiftSession]
  /// by setting the [RepRecord]'s foreign key `liftSessionId` to refer to the [LiftSession].
  Future<void> liftSession(
    _is.DatabaseSession session,
    RepRecord repRecord,
    _ik2vgyss.LiftSession liftSession, {
    _is.Transaction? transaction,
  }) async {
    if (repRecord.id == null) {
      throw ArgumentError.notNull('repRecord.id');
    }
    if (liftSession.id == null) {
      throw ArgumentError.notNull('liftSession.id');
    }

    var $repRecord = repRecord.copyWith(liftSessionId: liftSession.id);
    await session.db.updateRow<RepRecord>(
      $repRecord,
      columns: [RepRecord.t.liftSessionId],
      transaction: transaction,
    );
  }
}
