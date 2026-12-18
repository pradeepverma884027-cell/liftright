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

/// A site/team. The admin sees aggregates only, never individuals (B-05).
abstract class Team implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Team._({
    this.id,
    required this.name,
    required this.adminId,
    this.joinCodeHash,
    this.profileFlexion,
    this.profileTwist,
    this.profileLateral,
    this.profileSpeed,
    int? profileVersion,
    required this.createdAt,
  }) : profileVersion = profileVersion ?? 0;

  factory Team({
    int? id,
    required String name,
    required String adminId,
    String? joinCodeHash,
    double? profileFlexion,
    double? profileTwist,
    double? profileLateral,
    double? profileSpeed,
    int? profileVersion,
    required DateTime createdAt,
  }) = _TeamImpl;

  factory Team.fromJson(Map<String, dynamic> jsonSerialization) {
    return Team(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      adminId: jsonSerialization['adminId'] as String,
      joinCodeHash: jsonSerialization['joinCodeHash'] as String?,
      profileFlexion: (jsonSerialization['profileFlexion'] as num?)?.toDouble(),
      profileTwist: (jsonSerialization['profileTwist'] as num?)?.toDouble(),
      profileLateral: (jsonSerialization['profileLateral'] as num?)?.toDouble(),
      profileSpeed: (jsonSerialization['profileSpeed'] as num?)?.toDouble(),
      profileVersion: jsonSerialization['profileVersion'] as int?,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = TeamTable();

  static const db = TeamRepository._();

  @override
  int? id;

  String name;

  String adminId;

  String? joinCodeHash;

  /// Optional threshold profile published by the admin (B-07); workers must accept.
  double? profileFlexion;

  double? profileTwist;

  double? profileLateral;

  double? profileSpeed;

  int profileVersion;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Team]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Team copyWith({
    int? id,
    String? name,
    String? adminId,
    String? joinCodeHash,
    double? profileFlexion,
    double? profileTwist,
    double? profileLateral,
    double? profileSpeed,
    int? profileVersion,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Team',
      if (id != null) 'id': id,
      'name': name,
      'adminId': adminId,
      if (joinCodeHash != null) 'joinCodeHash': joinCodeHash,
      if (profileFlexion != null) 'profileFlexion': profileFlexion,
      if (profileTwist != null) 'profileTwist': profileTwist,
      if (profileLateral != null) 'profileLateral': profileLateral,
      if (profileSpeed != null) 'profileSpeed': profileSpeed,
      'profileVersion': profileVersion,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Team',
      if (id != null) 'id': id,
      'name': name,
      'adminId': adminId,
      if (profileFlexion != null) 'profileFlexion': profileFlexion,
      if (profileTwist != null) 'profileTwist': profileTwist,
      if (profileLateral != null) 'profileLateral': profileLateral,
      if (profileSpeed != null) 'profileSpeed': profileSpeed,
      'profileVersion': profileVersion,
      'createdAt': createdAt.toJson(),
    };
  }

  static TeamInclude include() {
    return TeamInclude._();
  }

  static TeamIncludeList includeList({
    _is.WhereExpressionBuilder<TeamTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TeamTable>? orderBy,
    _is.OrderByListBuilder<TeamTable>? orderByList,
    TeamInclude? include,
  }) {
    return TeamIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Team.t),
      orderByList: orderByList?.call(Team.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TeamImpl extends Team {
  _TeamImpl({
    int? id,
    required String name,
    required String adminId,
    String? joinCodeHash,
    double? profileFlexion,
    double? profileTwist,
    double? profileLateral,
    double? profileSpeed,
    int? profileVersion,
    required DateTime createdAt,
  }) : super._(
         id: id,
         name: name,
         adminId: adminId,
         joinCodeHash: joinCodeHash,
         profileFlexion: profileFlexion,
         profileTwist: profileTwist,
         profileLateral: profileLateral,
         profileSpeed: profileSpeed,
         profileVersion: profileVersion,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Team]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Team copyWith({
    Object? id = _Undefined,
    String? name,
    String? adminId,
    Object? joinCodeHash = _Undefined,
    Object? profileFlexion = _Undefined,
    Object? profileTwist = _Undefined,
    Object? profileLateral = _Undefined,
    Object? profileSpeed = _Undefined,
    int? profileVersion,
    DateTime? createdAt,
  }) {
    return Team(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      adminId: adminId ?? this.adminId,
      joinCodeHash: joinCodeHash is String? ? joinCodeHash : this.joinCodeHash,
      profileFlexion: profileFlexion is double?
          ? profileFlexion
          : this.profileFlexion,
      profileTwist: profileTwist is double? ? profileTwist : this.profileTwist,
      profileLateral: profileLateral is double?
          ? profileLateral
          : this.profileLateral,
      profileSpeed: profileSpeed is double? ? profileSpeed : this.profileSpeed,
      profileVersion: profileVersion ?? this.profileVersion,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class TeamUpdateTable extends _is.UpdateTable<TeamTable> {
  TeamUpdateTable(super.table);

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<String, String> adminId(String value) => _is.ColumnValue(
    table.adminId,
    value,
  );

  _is.ColumnValue<String, String> joinCodeHash(String? value) =>
      _is.ColumnValue(
        table.joinCodeHash,
        value,
      );

  _is.ColumnValue<double, double> profileFlexion(double? value) =>
      _is.ColumnValue(
        table.profileFlexion,
        value,
      );

  _is.ColumnValue<double, double> profileTwist(double? value) =>
      _is.ColumnValue(
        table.profileTwist,
        value,
      );

  _is.ColumnValue<double, double> profileLateral(double? value) =>
      _is.ColumnValue(
        table.profileLateral,
        value,
      );

  _is.ColumnValue<double, double> profileSpeed(double? value) =>
      _is.ColumnValue(
        table.profileSpeed,
        value,
      );

  _is.ColumnValue<int, int> profileVersion(int value) => _is.ColumnValue(
    table.profileVersion,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class TeamTable extends _is.Table<int?> {
  TeamTable({super.tableRelation}) : super(tableName: 'team') {
    updateTable = TeamUpdateTable(this);
    name = _is.ColumnString(
      'name',
      this,
    );
    adminId = _is.ColumnString(
      'adminId',
      this,
    );
    joinCodeHash = _is.ColumnString(
      'joinCodeHash',
      this,
    );
    profileFlexion = _is.ColumnDouble(
      'profileFlexion',
      this,
    );
    profileTwist = _is.ColumnDouble(
      'profileTwist',
      this,
    );
    profileLateral = _is.ColumnDouble(
      'profileLateral',
      this,
    );
    profileSpeed = _is.ColumnDouble(
      'profileSpeed',
      this,
    );
    profileVersion = _is.ColumnInt(
      'profileVersion',
      this,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final TeamUpdateTable updateTable;

  late final _is.ColumnString name;

  late final _is.ColumnString adminId;

  late final _is.ColumnString joinCodeHash;

  /// Optional threshold profile published by the admin (B-07); workers must accept.
  late final _is.ColumnDouble profileFlexion;

  late final _is.ColumnDouble profileTwist;

  late final _is.ColumnDouble profileLateral;

  late final _is.ColumnDouble profileSpeed;

  late final _is.ColumnInt profileVersion;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    name,
    adminId,
    joinCodeHash,
    profileFlexion,
    profileTwist,
    profileLateral,
    profileSpeed,
    profileVersion,
    createdAt,
  ];
}

class TeamInclude extends _is.IncludeObject {
  TeamInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Team.t;
}

class TeamIncludeList extends _is.IncludeList {
  TeamIncludeList._({
    _is.WhereExpressionBuilder<TeamTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Team.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Team.t;
}

class TeamRepository {
  const TeamRepository._();

  /// Returns a list of [Team]s matching the given query parameters.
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
  Future<List<Team>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TeamTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TeamTable>? orderBy,
    _is.OrderByListBuilder<TeamTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Team>(
      where: where?.call(Team.t),
      orderBy: orderBy?.call(Team.t),
      orderByList: orderByList?.call(Team.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Team]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Team.t`.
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
  _ida.Stream<List<Team>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TeamTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TeamTable>? orderBy,
    _is.OrderByListBuilder<TeamTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Team>(
      where: where?.call(Team.t),
      orderBy: orderBy?.call(Team.t),
      orderByList: orderByList?.call(Team.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Team] matching the given query parameters.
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
  Future<Team?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TeamTable>? where,
    int? offset,
    _is.OrderByBuilder<TeamTable>? orderBy,
    _is.OrderByListBuilder<TeamTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Team>(
      where: where?.call(Team.t),
      orderBy: orderBy?.call(Team.t),
      orderByList: orderByList?.call(Team.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Team] by its [id] or null if no such row exists.
  Future<Team?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Team>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Team]s in the list and returns the inserted rows.
  ///
  /// The returned [Team]s will have their `id` fields set.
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
  Future<List<Team>> insert(
    _is.DatabaseSession session,
    List<Team> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Team>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Team] and returns the inserted row.
  ///
  /// The returned [Team] will have its `id` field set.
  Future<Team> insertRow(
    _is.DatabaseSession session,
    Team row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Team>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Team]s in the list and returns the resulting rows.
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
  /// The returned [Team]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Team>> upsert(
    _is.DatabaseSession session,
    List<Team> rows, {
    required _is.ColumnSelections<TeamTable> conflictColumns,
    _is.ColumnSelections<TeamTable>? updateColumns,
    _is.WhereExpressionBuilder<TeamTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Team>(
      rows,
      conflictColumns: conflictColumns(Team.t),
      updateColumns: updateColumns?.call(Team.t),
      updateWhere: updateWhere?.call(Team.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Team] and returns the resulting row.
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
  /// The returned [Team] will have its `id` field set.
  Future<Team?> upsertRow(
    _is.DatabaseSession session,
    Team row, {
    required _is.ColumnSelections<TeamTable> conflictColumns,
    _is.ColumnSelections<TeamTable>? updateColumns,
    _is.WhereExpressionBuilder<TeamTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Team>(
      row,
      conflictColumns: conflictColumns(Team.t),
      updateColumns: updateColumns?.call(Team.t),
      updateWhere: updateWhere?.call(Team.t),
      transaction: transaction,
    );
  }

  /// Updates all [Team]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Team>> update(
    _is.DatabaseSession session,
    List<Team> rows, {
    _is.ColumnSelections<TeamTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Team>(
      rows,
      columns: columns?.call(Team.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Team]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Team> updateRow(
    _is.DatabaseSession session,
    Team row, {
    _is.ColumnSelections<TeamTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Team>(
      row,
      columns: columns?.call(Team.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Team] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Team?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<TeamUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Team>(
      id,
      columnValues: columnValues(Team.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Team]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Team>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<TeamUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<TeamTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TeamTable>? orderBy,
    _is.OrderByListBuilder<TeamTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Team>(
      columnValues: columnValues(Team.t.updateTable),
      where: where(Team.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Team.t),
      orderByList: orderByList?.call(Team.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Team]s in the list and returns the deleted rows.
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
  Future<List<Team>> delete(
    _is.DatabaseSession session,
    List<Team> rows, {
    _is.OrderByBuilder<TeamTable>? orderBy,
    _is.OrderByListBuilder<TeamTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Team>(
      rows,
      orderBy: orderBy?.call(Team.t),
      orderByList: orderByList?.call(Team.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Team].
  Future<Team> deleteRow(
    _is.DatabaseSession session,
    Team row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Team>(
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
  Future<List<Team>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<TeamTable> where,
    _is.OrderByBuilder<TeamTable>? orderBy,
    _is.OrderByListBuilder<TeamTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Team>(
      where: where(Team.t),
      orderBy: orderBy?.call(Team.t),
      orderByList: orderByList?.call(Team.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TeamTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Team>(
      where: where?.call(Team.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Team] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<TeamTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Team>(
      where: where(Team.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
