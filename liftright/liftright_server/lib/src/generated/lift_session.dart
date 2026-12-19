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
import 'rep_record.dart' as _iurai6k7;

/// Session summary. Never contains video or keypoints (PRD B-02).
abstract class LiftSession
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  LiftSession._({
    this.id,
    required this.clientId,
    required this.ownerId,
    this.calibrationClientId,
    required this.view,
    required this.startedAt,
    required this.endedAt,
    required this.mode,
    required this.flexionThreshold,
    required this.twistThreshold,
    required this.lateralThreshold,
    required this.speedThreshold,
    required this.exposureNeutralSec,
    required this.exposureModerateSec,
    required this.exposureAwkwardSec,
    required this.alertsFlexion,
    required this.alertsTwist,
    required this.alertsLateral,
    required this.alertsSpeed,
    required this.alertsStoop,
    required this.dataQualityFlags,
    required this.repCount,
    required this.repsWithin,
    required this.uploadedAt,
    this.reps,
  });

  factory LiftSession({
    int? id,
    required _is.UuidValue clientId,
    required String ownerId,
    _is.UuidValue? calibrationClientId,
    required String view,
    required DateTime startedAt,
    required DateTime endedAt,
    required String mode,
    required double flexionThreshold,
    required double twistThreshold,
    required double lateralThreshold,
    required double speedThreshold,
    required double exposureNeutralSec,
    required double exposureModerateSec,
    required double exposureAwkwardSec,
    required int alertsFlexion,
    required int alertsTwist,
    required int alertsLateral,
    required int alertsSpeed,
    required int alertsStoop,
    required List<String> dataQualityFlags,
    required int repCount,
    required int repsWithin,
    required DateTime uploadedAt,
    List<_iurai6k7.RepRecord>? reps,
  }) = _LiftSessionImpl;

  factory LiftSession.fromJson(Map<String, dynamic> jsonSerialization) {
    return LiftSession(
      id: jsonSerialization['id'] as int?,
      clientId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['clientId'],
      ),
      ownerId: jsonSerialization['ownerId'] as String,
      calibrationClientId: jsonSerialization['calibrationClientId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['calibrationClientId'],
            ),
      view: jsonSerialization['view'] as String,
      startedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['startedAt'],
      ),
      endedAt: _is.DateTimeJsonExtension.fromJson(jsonSerialization['endedAt']),
      mode: jsonSerialization['mode'] as String,
      flexionThreshold: (jsonSerialization['flexionThreshold'] as num)
          .toDouble(),
      twistThreshold: (jsonSerialization['twistThreshold'] as num).toDouble(),
      lateralThreshold: (jsonSerialization['lateralThreshold'] as num)
          .toDouble(),
      speedThreshold: (jsonSerialization['speedThreshold'] as num).toDouble(),
      exposureNeutralSec: (jsonSerialization['exposureNeutralSec'] as num)
          .toDouble(),
      exposureModerateSec: (jsonSerialization['exposureModerateSec'] as num)
          .toDouble(),
      exposureAwkwardSec: (jsonSerialization['exposureAwkwardSec'] as num)
          .toDouble(),
      alertsFlexion: jsonSerialization['alertsFlexion'] as int,
      alertsTwist: jsonSerialization['alertsTwist'] as int,
      alertsLateral: jsonSerialization['alertsLateral'] as int,
      alertsSpeed: jsonSerialization['alertsSpeed'] as int,
      alertsStoop: jsonSerialization['alertsStoop'] as int,
      dataQualityFlags: _ivmjk2jy.Protocol().deserialize<List<String>>(
        jsonSerialization['dataQualityFlags'],
      ),
      repCount: jsonSerialization['repCount'] as int,
      repsWithin: jsonSerialization['repsWithin'] as int,
      uploadedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['uploadedAt'],
      ),
      reps: jsonSerialization['reps'] == null
          ? null
          : _ivmjk2jy.Protocol().deserialize<List<_iurai6k7.RepRecord>>(
              jsonSerialization['reps'],
            ),
    );
  }

  static final t = LiftSessionTable();

  static const db = LiftSessionRepository._();

  @override
  int? id;

  /// Client-generated UUID; uploads are idempotent on this key.
  _is.UuidValue clientId;

  String ownerId;

  _is.UuidValue? calibrationClientId;

  /// side | front
  String view;

  DateTime startedAt;

  DateTime endedAt;

  /// feedback | quiet
  String mode;

  double flexionThreshold;

  double twistThreshold;

  double lateralThreshold;

  double speedThreshold;

  double exposureNeutralSec;

  double exposureModerateSec;

  double exposureAwkwardSec;

  int alertsFlexion;

  int alertsTwist;

  int alertsLateral;

  int alertsSpeed;

  int alertsStoop;

  List<String> dataQualityFlags;

  int repCount;

  int repsWithin;

  DateTime uploadedAt;

  List<_iurai6k7.RepRecord>? reps;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [LiftSession]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  LiftSession copyWith({
    int? id,
    _is.UuidValue? clientId,
    String? ownerId,
    _is.UuidValue? calibrationClientId = const _is.$UndefinedUuidValue(),
    String? view,
    DateTime? startedAt,
    DateTime? endedAt,
    String? mode,
    double? flexionThreshold,
    double? twistThreshold,
    double? lateralThreshold,
    double? speedThreshold,
    double? exposureNeutralSec,
    double? exposureModerateSec,
    double? exposureAwkwardSec,
    int? alertsFlexion,
    int? alertsTwist,
    int? alertsLateral,
    int? alertsSpeed,
    int? alertsStoop,
    List<String>? dataQualityFlags,
    int? repCount,
    int? repsWithin,
    DateTime? uploadedAt,
    List<_iurai6k7.RepRecord>? reps =
        const _is.$UndefinedList<_iurai6k7.RepRecord>(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LiftSession',
      if (id != null) 'id': id,
      'clientId': clientId.toJson(),
      'ownerId': ownerId,
      if (calibrationClientId != null)
        'calibrationClientId': calibrationClientId?.toJson(),
      'view': view,
      'startedAt': startedAt.toJson(),
      'endedAt': endedAt.toJson(),
      'mode': mode,
      'flexionThreshold': flexionThreshold,
      'twistThreshold': twistThreshold,
      'lateralThreshold': lateralThreshold,
      'speedThreshold': speedThreshold,
      'exposureNeutralSec': exposureNeutralSec,
      'exposureModerateSec': exposureModerateSec,
      'exposureAwkwardSec': exposureAwkwardSec,
      'alertsFlexion': alertsFlexion,
      'alertsTwist': alertsTwist,
      'alertsLateral': alertsLateral,
      'alertsSpeed': alertsSpeed,
      'alertsStoop': alertsStoop,
      'dataQualityFlags': dataQualityFlags.toJson(),
      'repCount': repCount,
      'repsWithin': repsWithin,
      'uploadedAt': uploadedAt.toJson(),
      if (reps != null) 'reps': reps?.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LiftSession',
      if (id != null) 'id': id,
      'clientId': clientId.toJson(),
      'ownerId': ownerId,
      if (calibrationClientId != null)
        'calibrationClientId': calibrationClientId?.toJson(),
      'view': view,
      'startedAt': startedAt.toJson(),
      'endedAt': endedAt.toJson(),
      'mode': mode,
      'flexionThreshold': flexionThreshold,
      'twistThreshold': twistThreshold,
      'lateralThreshold': lateralThreshold,
      'speedThreshold': speedThreshold,
      'exposureNeutralSec': exposureNeutralSec,
      'exposureModerateSec': exposureModerateSec,
      'exposureAwkwardSec': exposureAwkwardSec,
      'alertsFlexion': alertsFlexion,
      'alertsTwist': alertsTwist,
      'alertsLateral': alertsLateral,
      'alertsSpeed': alertsSpeed,
      'alertsStoop': alertsStoop,
      'dataQualityFlags': dataQualityFlags.toJson(),
      'repCount': repCount,
      'repsWithin': repsWithin,
      'uploadedAt': uploadedAt.toJson(),
      if (reps != null)
        'reps': reps?.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  static LiftSessionInclude include({_iurai6k7.RepRecordIncludeList? reps}) {
    return LiftSessionInclude._(reps: reps);
  }

  static LiftSessionIncludeList includeList({
    _is.WhereExpressionBuilder<LiftSessionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LiftSessionTable>? orderBy,
    _is.OrderByListBuilder<LiftSessionTable>? orderByList,
    LiftSessionInclude? include,
  }) {
    return LiftSessionIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LiftSession.t),
      orderByList: orderByList?.call(LiftSession.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LiftSessionImpl extends LiftSession {
  _LiftSessionImpl({
    int? id,
    required _is.UuidValue clientId,
    required String ownerId,
    _is.UuidValue? calibrationClientId,
    required String view,
    required DateTime startedAt,
    required DateTime endedAt,
    required String mode,
    required double flexionThreshold,
    required double twistThreshold,
    required double lateralThreshold,
    required double speedThreshold,
    required double exposureNeutralSec,
    required double exposureModerateSec,
    required double exposureAwkwardSec,
    required int alertsFlexion,
    required int alertsTwist,
    required int alertsLateral,
    required int alertsSpeed,
    required int alertsStoop,
    required List<String> dataQualityFlags,
    required int repCount,
    required int repsWithin,
    required DateTime uploadedAt,
    List<_iurai6k7.RepRecord>? reps,
  }) : super._(
         id: id,
         clientId: clientId,
         ownerId: ownerId,
         calibrationClientId: calibrationClientId,
         view: view,
         startedAt: startedAt,
         endedAt: endedAt,
         mode: mode,
         flexionThreshold: flexionThreshold,
         twistThreshold: twistThreshold,
         lateralThreshold: lateralThreshold,
         speedThreshold: speedThreshold,
         exposureNeutralSec: exposureNeutralSec,
         exposureModerateSec: exposureModerateSec,
         exposureAwkwardSec: exposureAwkwardSec,
         alertsFlexion: alertsFlexion,
         alertsTwist: alertsTwist,
         alertsLateral: alertsLateral,
         alertsSpeed: alertsSpeed,
         alertsStoop: alertsStoop,
         dataQualityFlags: dataQualityFlags,
         repCount: repCount,
         repsWithin: repsWithin,
         uploadedAt: uploadedAt,
         reps: reps,
       );

  /// Returns a shallow copy of this [LiftSession]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  LiftSession copyWith({
    Object? id = _Undefined,
    _is.UuidValue? clientId,
    String? ownerId,
    _is.UuidValue? calibrationClientId = const _is.$UndefinedUuidValue(),
    String? view,
    DateTime? startedAt,
    DateTime? endedAt,
    String? mode,
    double? flexionThreshold,
    double? twistThreshold,
    double? lateralThreshold,
    double? speedThreshold,
    double? exposureNeutralSec,
    double? exposureModerateSec,
    double? exposureAwkwardSec,
    int? alertsFlexion,
    int? alertsTwist,
    int? alertsLateral,
    int? alertsSpeed,
    int? alertsStoop,
    List<String>? dataQualityFlags,
    int? repCount,
    int? repsWithin,
    DateTime? uploadedAt,
    List<_iurai6k7.RepRecord>? reps =
        const _is.$UndefinedList<_iurai6k7.RepRecord>(),
  }) {
    return LiftSession(
      id: id is int? ? id : this.id,
      clientId: clientId ?? this.clientId,
      ownerId: ownerId ?? this.ownerId,
      calibrationClientId: calibrationClientId is _is.UndefinedSentinel
          ? this.calibrationClientId
          : calibrationClientId,
      view: view ?? this.view,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      mode: mode ?? this.mode,
      flexionThreshold: flexionThreshold ?? this.flexionThreshold,
      twistThreshold: twistThreshold ?? this.twistThreshold,
      lateralThreshold: lateralThreshold ?? this.lateralThreshold,
      speedThreshold: speedThreshold ?? this.speedThreshold,
      exposureNeutralSec: exposureNeutralSec ?? this.exposureNeutralSec,
      exposureModerateSec: exposureModerateSec ?? this.exposureModerateSec,
      exposureAwkwardSec: exposureAwkwardSec ?? this.exposureAwkwardSec,
      alertsFlexion: alertsFlexion ?? this.alertsFlexion,
      alertsTwist: alertsTwist ?? this.alertsTwist,
      alertsLateral: alertsLateral ?? this.alertsLateral,
      alertsSpeed: alertsSpeed ?? this.alertsSpeed,
      alertsStoop: alertsStoop ?? this.alertsStoop,
      dataQualityFlags:
          dataQualityFlags ?? this.dataQualityFlags.map((e0) => e0).toList(),
      repCount: repCount ?? this.repCount,
      repsWithin: repsWithin ?? this.repsWithin,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      reps: reps is _is.UndefinedSentinel
          ? this.reps?.map((e0) => e0.copyWith()).toList()
          : reps,
    );
  }
}

class LiftSessionUpdateTable extends _is.UpdateTable<LiftSessionTable> {
  LiftSessionUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> clientId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.clientId,
        value,
      );

  _is.ColumnValue<String, String> ownerId(String value) => _is.ColumnValue(
    table.ownerId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> calibrationClientId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.calibrationClientId,
    value,
  );

  _is.ColumnValue<String, String> view(String value) => _is.ColumnValue(
    table.view,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> startedAt(DateTime value) =>
      _is.ColumnValue(
        table.startedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> endedAt(DateTime value) =>
      _is.ColumnValue(
        table.endedAt,
        value,
      );

  _is.ColumnValue<String, String> mode(String value) => _is.ColumnValue(
    table.mode,
    value,
  );

  _is.ColumnValue<double, double> flexionThreshold(double value) =>
      _is.ColumnValue(
        table.flexionThreshold,
        value,
      );

  _is.ColumnValue<double, double> twistThreshold(double value) =>
      _is.ColumnValue(
        table.twistThreshold,
        value,
      );

  _is.ColumnValue<double, double> lateralThreshold(double value) =>
      _is.ColumnValue(
        table.lateralThreshold,
        value,
      );

  _is.ColumnValue<double, double> speedThreshold(double value) =>
      _is.ColumnValue(
        table.speedThreshold,
        value,
      );

  _is.ColumnValue<double, double> exposureNeutralSec(double value) =>
      _is.ColumnValue(
        table.exposureNeutralSec,
        value,
      );

  _is.ColumnValue<double, double> exposureModerateSec(double value) =>
      _is.ColumnValue(
        table.exposureModerateSec,
        value,
      );

  _is.ColumnValue<double, double> exposureAwkwardSec(double value) =>
      _is.ColumnValue(
        table.exposureAwkwardSec,
        value,
      );

  _is.ColumnValue<int, int> alertsFlexion(int value) => _is.ColumnValue(
    table.alertsFlexion,
    value,
  );

  _is.ColumnValue<int, int> alertsTwist(int value) => _is.ColumnValue(
    table.alertsTwist,
    value,
  );

  _is.ColumnValue<int, int> alertsLateral(int value) => _is.ColumnValue(
    table.alertsLateral,
    value,
  );

  _is.ColumnValue<int, int> alertsSpeed(int value) => _is.ColumnValue(
    table.alertsSpeed,
    value,
  );

  _is.ColumnValue<int, int> alertsStoop(int value) => _is.ColumnValue(
    table.alertsStoop,
    value,
  );

  _is.ColumnValue<List<String>, List<String>> dataQualityFlags(
    List<String> value,
  ) => _is.ColumnValue(
    table.dataQualityFlags,
    value,
  );

  _is.ColumnValue<int, int> repCount(int value) => _is.ColumnValue(
    table.repCount,
    value,
  );

  _is.ColumnValue<int, int> repsWithin(int value) => _is.ColumnValue(
    table.repsWithin,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> uploadedAt(DateTime value) =>
      _is.ColumnValue(
        table.uploadedAt,
        value,
      );
}

class LiftSessionTable extends _is.Table<int?> {
  LiftSessionTable({super.tableRelation}) : super(tableName: 'lift_session') {
    updateTable = LiftSessionUpdateTable(this);
    clientId = _is.ColumnUuid(
      'clientId',
      this,
    );
    ownerId = _is.ColumnString(
      'ownerId',
      this,
    );
    calibrationClientId = _is.ColumnUuid(
      'calibrationClientId',
      this,
    );
    view = _is.ColumnString(
      'view',
      this,
    );
    startedAt = _is.ColumnDateTime(
      'startedAt',
      this,
    );
    endedAt = _is.ColumnDateTime(
      'endedAt',
      this,
    );
    mode = _is.ColumnString(
      'mode',
      this,
    );
    flexionThreshold = _is.ColumnDouble(
      'flexionThreshold',
      this,
    );
    twistThreshold = _is.ColumnDouble(
      'twistThreshold',
      this,
    );
    lateralThreshold = _is.ColumnDouble(
      'lateralThreshold',
      this,
    );
    speedThreshold = _is.ColumnDouble(
      'speedThreshold',
      this,
    );
    exposureNeutralSec = _is.ColumnDouble(
      'exposureNeutralSec',
      this,
    );
    exposureModerateSec = _is.ColumnDouble(
      'exposureModerateSec',
      this,
    );
    exposureAwkwardSec = _is.ColumnDouble(
      'exposureAwkwardSec',
      this,
    );
    alertsFlexion = _is.ColumnInt(
      'alertsFlexion',
      this,
    );
    alertsTwist = _is.ColumnInt(
      'alertsTwist',
      this,
    );
    alertsLateral = _is.ColumnInt(
      'alertsLateral',
      this,
    );
    alertsSpeed = _is.ColumnInt(
      'alertsSpeed',
      this,
    );
    alertsStoop = _is.ColumnInt(
      'alertsStoop',
      this,
    );
    dataQualityFlags = _is.ColumnSerializable<List<String>>(
      'dataQualityFlags',
      this,
    );
    repCount = _is.ColumnInt(
      'repCount',
      this,
    );
    repsWithin = _is.ColumnInt(
      'repsWithin',
      this,
    );
    uploadedAt = _is.ColumnDateTime(
      'uploadedAt',
      this,
    );
  }

  late final LiftSessionUpdateTable updateTable;

  /// Client-generated UUID; uploads are idempotent on this key.
  late final _is.ColumnUuid clientId;

  late final _is.ColumnString ownerId;

  late final _is.ColumnUuid calibrationClientId;

  /// side | front
  late final _is.ColumnString view;

  late final _is.ColumnDateTime startedAt;

  late final _is.ColumnDateTime endedAt;

  /// feedback | quiet
  late final _is.ColumnString mode;

  late final _is.ColumnDouble flexionThreshold;

  late final _is.ColumnDouble twistThreshold;

  late final _is.ColumnDouble lateralThreshold;

  late final _is.ColumnDouble speedThreshold;

  late final _is.ColumnDouble exposureNeutralSec;

  late final _is.ColumnDouble exposureModerateSec;

  late final _is.ColumnDouble exposureAwkwardSec;

  late final _is.ColumnInt alertsFlexion;

  late final _is.ColumnInt alertsTwist;

  late final _is.ColumnInt alertsLateral;

  late final _is.ColumnInt alertsSpeed;

  late final _is.ColumnInt alertsStoop;

  late final _is.ColumnSerializable<List<String>> dataQualityFlags;

  late final _is.ColumnInt repCount;

  late final _is.ColumnInt repsWithin;

  late final _is.ColumnDateTime uploadedAt;

  _iurai6k7.RepRecordTable? ___reps;

  _is.ManyRelation<_iurai6k7.RepRecordTable>? _reps;

  _iurai6k7.RepRecordTable get __reps {
    if (___reps != null) return ___reps!;
    ___reps = _is.createRelationTable(
      relationFieldName: '__reps',
      field: LiftSession.t.id,
      foreignField: _iurai6k7.RepRecord.t.liftSessionId,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iurai6k7.RepRecordTable(tableRelation: foreignTableRelation),
    );
    return ___reps!;
  }

  _is.ManyRelation<_iurai6k7.RepRecordTable> get reps {
    if (_reps != null) return _reps!;
    var relationTable = _is.createRelationTable(
      relationFieldName: 'reps',
      field: LiftSession.t.id,
      foreignField: _iurai6k7.RepRecord.t.liftSessionId,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iurai6k7.RepRecordTable(tableRelation: foreignTableRelation),
    );
    _reps = _is.ManyRelation<_iurai6k7.RepRecordTable>(
      tableWithRelations: relationTable,
      table: _iurai6k7.RepRecordTable(
        tableRelation: relationTable.tableRelation!.lastRelation,
      ),
    );
    return _reps!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    clientId,
    ownerId,
    calibrationClientId,
    view,
    startedAt,
    endedAt,
    mode,
    flexionThreshold,
    twistThreshold,
    lateralThreshold,
    speedThreshold,
    exposureNeutralSec,
    exposureModerateSec,
    exposureAwkwardSec,
    alertsFlexion,
    alertsTwist,
    alertsLateral,
    alertsSpeed,
    alertsStoop,
    dataQualityFlags,
    repCount,
    repsWithin,
    uploadedAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'reps') {
      return __reps;
    }
    return null;
  }
}

class LiftSessionInclude extends _is.IncludeObject {
  LiftSessionInclude._({_iurai6k7.RepRecordIncludeList? reps}) {
    _reps = reps;
  }

  _iurai6k7.RepRecordIncludeList? _reps;

  @override
  Map<String, _is.Include?> get includes => {'reps': _reps};

  @override
  _is.Table<int?> get table => LiftSession.t;
}

class LiftSessionIncludeList extends _is.IncludeList {
  LiftSessionIncludeList._({
    _is.WhereExpressionBuilder<LiftSessionTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(LiftSession.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => LiftSession.t;
}

class LiftSessionRepository {
  const LiftSessionRepository._();

  final attach = const LiftSessionAttachRepository._();

  final attachRow = const LiftSessionAttachRowRepository._();

  /// Returns a list of [LiftSession]s matching the given query parameters.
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
  Future<List<LiftSession>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LiftSessionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LiftSessionTable>? orderBy,
    _is.OrderByListBuilder<LiftSessionTable>? orderByList,
    _is.Transaction? transaction,
    LiftSessionInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<LiftSession>(
      where: where?.call(LiftSession.t),
      orderBy: orderBy?.call(LiftSession.t),
      orderByList: orderByList?.call(LiftSession.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [LiftSession]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `LiftSession.t`.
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
  _ida.Stream<List<LiftSession>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LiftSessionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LiftSessionTable>? orderBy,
    _is.OrderByListBuilder<LiftSessionTable>? orderByList,
    LiftSessionInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<LiftSession>(
      where: where?.call(LiftSession.t),
      orderBy: orderBy?.call(LiftSession.t),
      orderByList: orderByList?.call(LiftSession.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [LiftSession] matching the given query parameters.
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
  Future<LiftSession?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LiftSessionTable>? where,
    int? offset,
    _is.OrderByBuilder<LiftSessionTable>? orderBy,
    _is.OrderByListBuilder<LiftSessionTable>? orderByList,
    _is.Transaction? transaction,
    LiftSessionInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<LiftSession>(
      where: where?.call(LiftSession.t),
      orderBy: orderBy?.call(LiftSession.t),
      orderByList: orderByList?.call(LiftSession.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [LiftSession] by its [id] or null if no such row exists.
  Future<LiftSession?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    LiftSessionInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<LiftSession>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [LiftSession]s in the list and returns the inserted rows.
  ///
  /// The returned [LiftSession]s will have their `id` fields set.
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
  Future<List<LiftSession>> insert(
    _is.DatabaseSession session,
    List<LiftSession> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<LiftSession>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [LiftSession] and returns the inserted row.
  ///
  /// The returned [LiftSession] will have its `id` field set.
  Future<LiftSession> insertRow(
    _is.DatabaseSession session,
    LiftSession row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<LiftSession>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [LiftSession]s in the list and returns the resulting rows.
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
  /// The returned [LiftSession]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LiftSession>> upsert(
    _is.DatabaseSession session,
    List<LiftSession> rows, {
    required _is.ColumnSelections<LiftSessionTable> conflictColumns,
    _is.ColumnSelections<LiftSessionTable>? updateColumns,
    _is.WhereExpressionBuilder<LiftSessionTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<LiftSession>(
      rows,
      conflictColumns: conflictColumns(LiftSession.t),
      updateColumns: updateColumns?.call(LiftSession.t),
      updateWhere: updateWhere?.call(LiftSession.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [LiftSession] and returns the resulting row.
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
  /// The returned [LiftSession] will have its `id` field set.
  Future<LiftSession?> upsertRow(
    _is.DatabaseSession session,
    LiftSession row, {
    required _is.ColumnSelections<LiftSessionTable> conflictColumns,
    _is.ColumnSelections<LiftSessionTable>? updateColumns,
    _is.WhereExpressionBuilder<LiftSessionTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<LiftSession>(
      row,
      conflictColumns: conflictColumns(LiftSession.t),
      updateColumns: updateColumns?.call(LiftSession.t),
      updateWhere: updateWhere?.call(LiftSession.t),
      transaction: transaction,
    );
  }

  /// Updates all [LiftSession]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LiftSession>> update(
    _is.DatabaseSession session,
    List<LiftSession> rows, {
    _is.ColumnSelections<LiftSessionTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<LiftSession>(
      rows,
      columns: columns?.call(LiftSession.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [LiftSession]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<LiftSession> updateRow(
    _is.DatabaseSession session,
    LiftSession row, {
    _is.ColumnSelections<LiftSessionTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<LiftSession>(
      row,
      columns: columns?.call(LiftSession.t),
      transaction: transaction,
    );
  }

  /// Updates a single [LiftSession] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<LiftSession?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<LiftSessionUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<LiftSession>(
      id,
      columnValues: columnValues(LiftSession.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [LiftSession]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LiftSession>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<LiftSessionUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<LiftSessionTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LiftSessionTable>? orderBy,
    _is.OrderByListBuilder<LiftSessionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<LiftSession>(
      columnValues: columnValues(LiftSession.t.updateTable),
      where: where(LiftSession.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LiftSession.t),
      orderByList: orderByList?.call(LiftSession.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [LiftSession]s in the list and returns the deleted rows.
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
  Future<List<LiftSession>> delete(
    _is.DatabaseSession session,
    List<LiftSession> rows, {
    _is.OrderByBuilder<LiftSessionTable>? orderBy,
    _is.OrderByListBuilder<LiftSessionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<LiftSession>(
      rows,
      orderBy: orderBy?.call(LiftSession.t),
      orderByList: orderByList?.call(LiftSession.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [LiftSession].
  Future<LiftSession> deleteRow(
    _is.DatabaseSession session,
    LiftSession row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<LiftSession>(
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
  Future<List<LiftSession>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<LiftSessionTable> where,
    _is.OrderByBuilder<LiftSessionTable>? orderBy,
    _is.OrderByListBuilder<LiftSessionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<LiftSession>(
      where: where(LiftSession.t),
      orderBy: orderBy?.call(LiftSession.t),
      orderByList: orderByList?.call(LiftSession.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LiftSessionTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<LiftSession>(
      where: where?.call(LiftSession.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [LiftSession] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<LiftSessionTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<LiftSession>(
      where: where(LiftSession.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class LiftSessionAttachRepository {
  const LiftSessionAttachRepository._();

  /// Creates a relation between this [LiftSession] and the given [RepRecord]s
  /// by setting each [RepRecord]'s foreign key `liftSessionId` to refer to this [LiftSession].
  Future<void> reps(
    _is.DatabaseSession session,
    LiftSession liftSession,
    List<_iurai6k7.RepRecord> repRecord, {
    _is.Transaction? transaction,
  }) async {
    if (repRecord.any((e) => e.id == null)) {
      throw ArgumentError.notNull('repRecord.id');
    }
    if (liftSession.id == null) {
      throw ArgumentError.notNull('liftSession.id');
    }

    var $repRecord = repRecord
        .map((e) => e.copyWith(liftSessionId: liftSession.id))
        .toList();
    await session.db.update<_iurai6k7.RepRecord>(
      $repRecord,
      columns: [_iurai6k7.RepRecord.t.liftSessionId],
      transaction: transaction,
    );
  }
}

class LiftSessionAttachRowRepository {
  const LiftSessionAttachRowRepository._();

  /// Creates a relation between this [LiftSession] and the given [RepRecord]
  /// by setting the [RepRecord]'s foreign key `liftSessionId` to refer to this [LiftSession].
  Future<void> reps(
    _is.DatabaseSession session,
    LiftSession liftSession,
    _iurai6k7.RepRecord repRecord, {
    _is.Transaction? transaction,
  }) async {
    if (repRecord.id == null) {
      throw ArgumentError.notNull('repRecord.id');
    }
    if (liftSession.id == null) {
      throw ArgumentError.notNull('liftSession.id');
    }

    var $repRecord = repRecord.copyWith(liftSessionId: liftSession.id);
    await session.db.updateRow<_iurai6k7.RepRecord>(
      $repRecord,
      columns: [_iurai6k7.RepRecord.t.liftSessionId],
      transaction: transaction,
    );
  }
}
