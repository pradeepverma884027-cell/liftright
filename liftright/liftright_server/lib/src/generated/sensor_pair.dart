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

abstract class SensorPair
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  SensorPair._({
    this.id,
    required this.ownerId,
    required this.thoraxId,
    required this.pelvisId,
    this.firmware,
    required this.createdAt,
  });

  factory SensorPair({
    int? id,
    required String ownerId,
    required String thoraxId,
    required String pelvisId,
    String? firmware,
    required DateTime createdAt,
  }) = _SensorPairImpl;

  factory SensorPair.fromJson(Map<String, dynamic> jsonSerialization) {
    return SensorPair(
      id: jsonSerialization['id'] as int?,
      ownerId: jsonSerialization['ownerId'] as String,
      thoraxId: jsonSerialization['thoraxId'] as String,
      pelvisId: jsonSerialization['pelvisId'] as String,
      firmware: jsonSerialization['firmware'] as String?,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = SensorPairTable();

  static const db = SensorPairRepository._();

  @override
  int? id;

  String ownerId;

  String thoraxId;

  String pelvisId;

  String? firmware;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [SensorPair]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  SensorPair copyWith({
    int? id,
    String? ownerId,
    String? thoraxId,
    String? pelvisId,
    String? firmware,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SensorPair',
      if (id != null) 'id': id,
      'ownerId': ownerId,
      'thoraxId': thoraxId,
      'pelvisId': pelvisId,
      if (firmware != null) 'firmware': firmware,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SensorPair',
      if (id != null) 'id': id,
      'ownerId': ownerId,
      'thoraxId': thoraxId,
      'pelvisId': pelvisId,
      if (firmware != null) 'firmware': firmware,
      'createdAt': createdAt.toJson(),
    };
  }

  static SensorPairInclude include() {
    return SensorPairInclude._();
  }

  static SensorPairIncludeList includeList({
    _is.WhereExpressionBuilder<SensorPairTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SensorPairTable>? orderBy,
    _is.OrderByListBuilder<SensorPairTable>? orderByList,
    SensorPairInclude? include,
  }) {
    return SensorPairIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SensorPair.t),
      orderByList: orderByList?.call(SensorPair.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SensorPairImpl extends SensorPair {
  _SensorPairImpl({
    int? id,
    required String ownerId,
    required String thoraxId,
    required String pelvisId,
    String? firmware,
    required DateTime createdAt,
  }) : super._(
         id: id,
         ownerId: ownerId,
         thoraxId: thoraxId,
         pelvisId: pelvisId,
         firmware: firmware,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [SensorPair]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  SensorPair copyWith({
    Object? id = _Undefined,
    String? ownerId,
    String? thoraxId,
    String? pelvisId,
    Object? firmware = _Undefined,
    DateTime? createdAt,
  }) {
    return SensorPair(
      id: id is int? ? id : this.id,
      ownerId: ownerId ?? this.ownerId,
      thoraxId: thoraxId ?? this.thoraxId,
      pelvisId: pelvisId ?? this.pelvisId,
      firmware: firmware is String? ? firmware : this.firmware,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class SensorPairUpdateTable extends _is.UpdateTable<SensorPairTable> {
  SensorPairUpdateTable(super.table);

  _is.ColumnValue<String, String> ownerId(String value) => _is.ColumnValue(
    table.ownerId,
    value,
  );

  _is.ColumnValue<String, String> thoraxId(String value) => _is.ColumnValue(
    table.thoraxId,
    value,
  );

  _is.ColumnValue<String, String> pelvisId(String value) => _is.ColumnValue(
    table.pelvisId,
    value,
  );

  _is.ColumnValue<String, String> firmware(String? value) => _is.ColumnValue(
    table.firmware,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class SensorPairTable extends _is.Table<int?> {
  SensorPairTable({super.tableRelation}) : super(tableName: 'sensor_pair') {
    updateTable = SensorPairUpdateTable(this);
    ownerId = _is.ColumnString(
      'ownerId',
      this,
    );
    thoraxId = _is.ColumnString(
      'thoraxId',
      this,
    );
    pelvisId = _is.ColumnString(
      'pelvisId',
      this,
    );
    firmware = _is.ColumnString(
      'firmware',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final SensorPairUpdateTable updateTable;

  late final _is.ColumnString ownerId;

  late final _is.ColumnString thoraxId;

  late final _is.ColumnString pelvisId;

  late final _is.ColumnString firmware;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    ownerId,
    thoraxId,
    pelvisId,
    firmware,
    createdAt,
  ];
}

class SensorPairInclude extends _is.IncludeObject {
  SensorPairInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => SensorPair.t;
}

class SensorPairIncludeList extends _is.IncludeList {
  SensorPairIncludeList._({
    _is.WhereExpressionBuilder<SensorPairTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(SensorPair.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => SensorPair.t;
}

class SensorPairRepository {
  const SensorPairRepository._();

  /// Returns a list of [SensorPair]s matching the given query parameters.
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
  Future<List<SensorPair>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SensorPairTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SensorPairTable>? orderBy,
    _is.OrderByListBuilder<SensorPairTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<SensorPair>(
      where: where?.call(SensorPair.t),
      orderBy: orderBy?.call(SensorPair.t),
      orderByList: orderByList?.call(SensorPair.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [SensorPair]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `SensorPair.t`.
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
  _ida.Stream<List<SensorPair>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SensorPairTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SensorPairTable>? orderBy,
    _is.OrderByListBuilder<SensorPairTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<SensorPair>(
      where: where?.call(SensorPair.t),
      orderBy: orderBy?.call(SensorPair.t),
      orderByList: orderByList?.call(SensorPair.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [SensorPair] matching the given query parameters.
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
  Future<SensorPair?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SensorPairTable>? where,
    int? offset,
    _is.OrderByBuilder<SensorPairTable>? orderBy,
    _is.OrderByListBuilder<SensorPairTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<SensorPair>(
      where: where?.call(SensorPair.t),
      orderBy: orderBy?.call(SensorPair.t),
      orderByList: orderByList?.call(SensorPair.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [SensorPair] by its [id] or null if no such row exists.
  Future<SensorPair?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<SensorPair>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [SensorPair]s in the list and returns the inserted rows.
  ///
  /// The returned [SensorPair]s will have their `id` fields set.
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
  Future<List<SensorPair>> insert(
    _is.DatabaseSession session,
    List<SensorPair> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<SensorPair>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [SensorPair] and returns the inserted row.
  ///
  /// The returned [SensorPair] will have its `id` field set.
  Future<SensorPair> insertRow(
    _is.DatabaseSession session,
    SensorPair row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<SensorPair>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [SensorPair]s in the list and returns the resulting rows.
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
  /// The returned [SensorPair]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SensorPair>> upsert(
    _is.DatabaseSession session,
    List<SensorPair> rows, {
    required _is.ColumnSelections<SensorPairTable> conflictColumns,
    _is.ColumnSelections<SensorPairTable>? updateColumns,
    _is.WhereExpressionBuilder<SensorPairTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<SensorPair>(
      rows,
      conflictColumns: conflictColumns(SensorPair.t),
      updateColumns: updateColumns?.call(SensorPair.t),
      updateWhere: updateWhere?.call(SensorPair.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [SensorPair] and returns the resulting row.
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
  /// The returned [SensorPair] will have its `id` field set.
  Future<SensorPair?> upsertRow(
    _is.DatabaseSession session,
    SensorPair row, {
    required _is.ColumnSelections<SensorPairTable> conflictColumns,
    _is.ColumnSelections<SensorPairTable>? updateColumns,
    _is.WhereExpressionBuilder<SensorPairTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<SensorPair>(
      row,
      conflictColumns: conflictColumns(SensorPair.t),
      updateColumns: updateColumns?.call(SensorPair.t),
      updateWhere: updateWhere?.call(SensorPair.t),
      transaction: transaction,
    );
  }

  /// Updates all [SensorPair]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SensorPair>> update(
    _is.DatabaseSession session,
    List<SensorPair> rows, {
    _is.ColumnSelections<SensorPairTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<SensorPair>(
      rows,
      columns: columns?.call(SensorPair.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [SensorPair]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<SensorPair> updateRow(
    _is.DatabaseSession session,
    SensorPair row, {
    _is.ColumnSelections<SensorPairTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<SensorPair>(
      row,
      columns: columns?.call(SensorPair.t),
      transaction: transaction,
    );
  }

  /// Updates a single [SensorPair] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<SensorPair?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<SensorPairUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<SensorPair>(
      id,
      columnValues: columnValues(SensorPair.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [SensorPair]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SensorPair>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<SensorPairUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<SensorPairTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SensorPairTable>? orderBy,
    _is.OrderByListBuilder<SensorPairTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<SensorPair>(
      columnValues: columnValues(SensorPair.t.updateTable),
      where: where(SensorPair.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SensorPair.t),
      orderByList: orderByList?.call(SensorPair.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [SensorPair]s in the list and returns the deleted rows.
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
  Future<List<SensorPair>> delete(
    _is.DatabaseSession session,
    List<SensorPair> rows, {
    _is.OrderByBuilder<SensorPairTable>? orderBy,
    _is.OrderByListBuilder<SensorPairTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<SensorPair>(
      rows,
      orderBy: orderBy?.call(SensorPair.t),
      orderByList: orderByList?.call(SensorPair.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [SensorPair].
  Future<SensorPair> deleteRow(
    _is.DatabaseSession session,
    SensorPair row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<SensorPair>(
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
  Future<List<SensorPair>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SensorPairTable> where,
    _is.OrderByBuilder<SensorPairTable>? orderBy,
    _is.OrderByListBuilder<SensorPairTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<SensorPair>(
      where: where(SensorPair.t),
      orderBy: orderBy?.call(SensorPair.t),
      orderByList: orderByList?.call(SensorPair.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SensorPairTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<SensorPair>(
      where: where?.call(SensorPair.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [SensorPair] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SensorPairTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<SensorPair>(
      where: where(SensorPair.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
