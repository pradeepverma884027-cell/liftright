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

/// Worker-controlled share with a coach/physio (B-04). Redeemed with a one-time code.
abstract class ShareGrant
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  ShareGrant._({
    this.id,
    required this.ownerId,
    this.codeHash,
    this.granteeId,
    required this.scope,
    required this.createdAt,
    required this.expiresAt,
    this.revokedAt,
  });

  factory ShareGrant({
    int? id,
    required String ownerId,
    String? codeHash,
    String? granteeId,
    required String scope,
    required DateTime createdAt,
    required DateTime expiresAt,
    DateTime? revokedAt,
  }) = _ShareGrantImpl;

  factory ShareGrant.fromJson(Map<String, dynamic> jsonSerialization) {
    return ShareGrant(
      id: jsonSerialization['id'] as int?,
      ownerId: jsonSerialization['ownerId'] as String,
      codeHash: jsonSerialization['codeHash'] as String?,
      granteeId: jsonSerialization['granteeId'] as String?,
      scope: jsonSerialization['scope'] as String,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      expiresAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
      revokedAt: jsonSerialization['revokedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['revokedAt']),
    );
  }

  static final t = ShareGrantTable();

  static const db = ShareGrantRepository._();

  @override
  int? id;

  String ownerId;

  /// SHA-256 of the share code; the plaintext code is shown to the owner once.
  String? codeHash;

  String? granteeId;

  /// summary | sessions
  String scope;

  DateTime createdAt;

  DateTime expiresAt;

  DateTime? revokedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [ShareGrant]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ShareGrant copyWith({
    int? id,
    String? ownerId,
    String? codeHash,
    String? granteeId,
    String? scope,
    DateTime? createdAt,
    DateTime? expiresAt,
    DateTime? revokedAt = const _is.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ShareGrant',
      if (id != null) 'id': id,
      'ownerId': ownerId,
      if (codeHash != null) 'codeHash': codeHash,
      if (granteeId != null) 'granteeId': granteeId,
      'scope': scope,
      'createdAt': createdAt.toJson(),
      'expiresAt': expiresAt.toJson(),
      if (revokedAt != null) 'revokedAt': revokedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ShareGrant',
      if (id != null) 'id': id,
      'ownerId': ownerId,
      if (granteeId != null) 'granteeId': granteeId,
      'scope': scope,
      'createdAt': createdAt.toJson(),
      'expiresAt': expiresAt.toJson(),
      if (revokedAt != null) 'revokedAt': revokedAt?.toJson(),
    };
  }

  static ShareGrantInclude include() {
    return ShareGrantInclude._();
  }

  static ShareGrantIncludeList includeList({
    _is.WhereExpressionBuilder<ShareGrantTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ShareGrantTable>? orderBy,
    _is.OrderByListBuilder<ShareGrantTable>? orderByList,
    ShareGrantInclude? include,
  }) {
    return ShareGrantIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ShareGrant.t),
      orderByList: orderByList?.call(ShareGrant.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ShareGrantImpl extends ShareGrant {
  _ShareGrantImpl({
    int? id,
    required String ownerId,
    String? codeHash,
    String? granteeId,
    required String scope,
    required DateTime createdAt,
    required DateTime expiresAt,
    DateTime? revokedAt,
  }) : super._(
         id: id,
         ownerId: ownerId,
         codeHash: codeHash,
         granteeId: granteeId,
         scope: scope,
         createdAt: createdAt,
         expiresAt: expiresAt,
         revokedAt: revokedAt,
       );

  /// Returns a shallow copy of this [ShareGrant]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ShareGrant copyWith({
    Object? id = _Undefined,
    String? ownerId,
    Object? codeHash = _Undefined,
    Object? granteeId = _Undefined,
    String? scope,
    DateTime? createdAt,
    DateTime? expiresAt,
    DateTime? revokedAt = const _is.$UndefinedDateTime(),
  }) {
    return ShareGrant(
      id: id is int? ? id : this.id,
      ownerId: ownerId ?? this.ownerId,
      codeHash: codeHash is String? ? codeHash : this.codeHash,
      granteeId: granteeId is String? ? granteeId : this.granteeId,
      scope: scope ?? this.scope,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      revokedAt: revokedAt is _is.UndefinedSentinel
          ? this.revokedAt
          : revokedAt,
    );
  }
}

class ShareGrantUpdateTable extends _is.UpdateTable<ShareGrantTable> {
  ShareGrantUpdateTable(super.table);

  _is.ColumnValue<String, String> ownerId(String value) => _is.ColumnValue(
    table.ownerId,
    value,
  );

  _is.ColumnValue<String, String> codeHash(String? value) => _is.ColumnValue(
    table.codeHash,
    value,
  );

  _is.ColumnValue<String, String> granteeId(String? value) => _is.ColumnValue(
    table.granteeId,
    value,
  );

  _is.ColumnValue<String, String> scope(String value) => _is.ColumnValue(
    table.scope,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> expiresAt(DateTime value) =>
      _is.ColumnValue(
        table.expiresAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> revokedAt(DateTime? value) =>
      _is.ColumnValue(
        table.revokedAt,
        value,
      );
}

class ShareGrantTable extends _is.Table<int?> {
  ShareGrantTable({super.tableRelation}) : super(tableName: 'share_grant') {
    updateTable = ShareGrantUpdateTable(this);
    ownerId = _is.ColumnString(
      'ownerId',
      this,
    );
    codeHash = _is.ColumnString(
      'codeHash',
      this,
    );
    granteeId = _is.ColumnString(
      'granteeId',
      this,
    );
    scope = _is.ColumnString(
      'scope',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
    expiresAt = _is.ColumnDateTime(
      'expiresAt',
      this,
    );
    revokedAt = _is.ColumnDateTime(
      'revokedAt',
      this,
    );
  }

  late final ShareGrantUpdateTable updateTable;

  late final _is.ColumnString ownerId;

  /// SHA-256 of the share code; the plaintext code is shown to the owner once.
  late final _is.ColumnString codeHash;

  late final _is.ColumnString granteeId;

  /// summary | sessions
  late final _is.ColumnString scope;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime expiresAt;

  late final _is.ColumnDateTime revokedAt;

  @override
  List<_is.Column> get columns => [
    id,
    ownerId,
    codeHash,
    granteeId,
    scope,
    createdAt,
    expiresAt,
    revokedAt,
  ];
}

class ShareGrantInclude extends _is.IncludeObject {
  ShareGrantInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => ShareGrant.t;
}

class ShareGrantIncludeList extends _is.IncludeList {
  ShareGrantIncludeList._({
    _is.WhereExpressionBuilder<ShareGrantTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ShareGrant.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => ShareGrant.t;
}

class ShareGrantRepository {
  const ShareGrantRepository._();

  /// Returns a list of [ShareGrant]s matching the given query parameters.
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
  Future<List<ShareGrant>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ShareGrantTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ShareGrantTable>? orderBy,
    _is.OrderByListBuilder<ShareGrantTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ShareGrant>(
      where: where?.call(ShareGrant.t),
      orderBy: orderBy?.call(ShareGrant.t),
      orderByList: orderByList?.call(ShareGrant.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ShareGrant]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ShareGrant.t`.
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
  _ida.Stream<List<ShareGrant>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ShareGrantTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ShareGrantTable>? orderBy,
    _is.OrderByListBuilder<ShareGrantTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ShareGrant>(
      where: where?.call(ShareGrant.t),
      orderBy: orderBy?.call(ShareGrant.t),
      orderByList: orderByList?.call(ShareGrant.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ShareGrant] matching the given query parameters.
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
  Future<ShareGrant?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ShareGrantTable>? where,
    int? offset,
    _is.OrderByBuilder<ShareGrantTable>? orderBy,
    _is.OrderByListBuilder<ShareGrantTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ShareGrant>(
      where: where?.call(ShareGrant.t),
      orderBy: orderBy?.call(ShareGrant.t),
      orderByList: orderByList?.call(ShareGrant.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ShareGrant] by its [id] or null if no such row exists.
  Future<ShareGrant?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ShareGrant>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ShareGrant]s in the list and returns the inserted rows.
  ///
  /// The returned [ShareGrant]s will have their `id` fields set.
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
  Future<List<ShareGrant>> insert(
    _is.DatabaseSession session,
    List<ShareGrant> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ShareGrant>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ShareGrant] and returns the inserted row.
  ///
  /// The returned [ShareGrant] will have its `id` field set.
  Future<ShareGrant> insertRow(
    _is.DatabaseSession session,
    ShareGrant row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ShareGrant>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ShareGrant]s in the list and returns the resulting rows.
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
  /// The returned [ShareGrant]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ShareGrant>> upsert(
    _is.DatabaseSession session,
    List<ShareGrant> rows, {
    required _is.ColumnSelections<ShareGrantTable> conflictColumns,
    _is.ColumnSelections<ShareGrantTable>? updateColumns,
    _is.WhereExpressionBuilder<ShareGrantTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ShareGrant>(
      rows,
      conflictColumns: conflictColumns(ShareGrant.t),
      updateColumns: updateColumns?.call(ShareGrant.t),
      updateWhere: updateWhere?.call(ShareGrant.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ShareGrant] and returns the resulting row.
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
  /// The returned [ShareGrant] will have its `id` field set.
  Future<ShareGrant?> upsertRow(
    _is.DatabaseSession session,
    ShareGrant row, {
    required _is.ColumnSelections<ShareGrantTable> conflictColumns,
    _is.ColumnSelections<ShareGrantTable>? updateColumns,
    _is.WhereExpressionBuilder<ShareGrantTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ShareGrant>(
      row,
      conflictColumns: conflictColumns(ShareGrant.t),
      updateColumns: updateColumns?.call(ShareGrant.t),
      updateWhere: updateWhere?.call(ShareGrant.t),
      transaction: transaction,
    );
  }

  /// Updates all [ShareGrant]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ShareGrant>> update(
    _is.DatabaseSession session,
    List<ShareGrant> rows, {
    _is.ColumnSelections<ShareGrantTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ShareGrant>(
      rows,
      columns: columns?.call(ShareGrant.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ShareGrant]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ShareGrant> updateRow(
    _is.DatabaseSession session,
    ShareGrant row, {
    _is.ColumnSelections<ShareGrantTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ShareGrant>(
      row,
      columns: columns?.call(ShareGrant.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ShareGrant] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ShareGrant?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ShareGrantUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ShareGrant>(
      id,
      columnValues: columnValues(ShareGrant.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ShareGrant]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ShareGrant>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ShareGrantUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ShareGrantTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ShareGrantTable>? orderBy,
    _is.OrderByListBuilder<ShareGrantTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ShareGrant>(
      columnValues: columnValues(ShareGrant.t.updateTable),
      where: where(ShareGrant.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ShareGrant.t),
      orderByList: orderByList?.call(ShareGrant.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ShareGrant]s in the list and returns the deleted rows.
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
  Future<List<ShareGrant>> delete(
    _is.DatabaseSession session,
    List<ShareGrant> rows, {
    _is.OrderByBuilder<ShareGrantTable>? orderBy,
    _is.OrderByListBuilder<ShareGrantTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ShareGrant>(
      rows,
      orderBy: orderBy?.call(ShareGrant.t),
      orderByList: orderByList?.call(ShareGrant.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ShareGrant].
  Future<ShareGrant> deleteRow(
    _is.DatabaseSession session,
    ShareGrant row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ShareGrant>(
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
  Future<List<ShareGrant>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ShareGrantTable> where,
    _is.OrderByBuilder<ShareGrantTable>? orderBy,
    _is.OrderByListBuilder<ShareGrantTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ShareGrant>(
      where: where(ShareGrant.t),
      orderBy: orderBy?.call(ShareGrant.t),
      orderByList: orderByList?.call(ShareGrant.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ShareGrantTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ShareGrant>(
      where: where?.call(ShareGrant.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ShareGrant] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ShareGrantTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ShareGrant>(
      where: where(ShareGrant.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
