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
import 'package:liftright_client/src/protocol/protocol.dart' as _i08izpn4;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'rep_record.dart' as _iurai6k7;

/// Session summary. Never contains video or keypoints (PRD B-02).
abstract class LiftSession
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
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
    required _isc.UuidValue clientId,
    required String ownerId,
    _isc.UuidValue? calibrationClientId,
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
      clientId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['clientId'],
      ),
      ownerId: jsonSerialization['ownerId'] as String,
      calibrationClientId: jsonSerialization['calibrationClientId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['calibrationClientId'],
            ),
      view: jsonSerialization['view'] as String,
      startedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['startedAt'],
      ),
      endedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['endedAt'],
      ),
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
      dataQualityFlags: _i08izpn4.Protocol().deserialize<List<String>>(
        jsonSerialization['dataQualityFlags'],
      ),
      repCount: jsonSerialization['repCount'] as int,
      repsWithin: jsonSerialization['repsWithin'] as int,
      uploadedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['uploadedAt'],
      ),
      reps: jsonSerialization['reps'] == null
          ? null
          : _i08izpn4.Protocol().deserialize<List<_iurai6k7.RepRecord>>(
              jsonSerialization['reps'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Client-generated UUID; uploads are idempotent on this key.
  _isc.UuidValue clientId;

  String ownerId;

  _isc.UuidValue? calibrationClientId;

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

  /// Returns a shallow copy of this [LiftSession]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LiftSession copyWith({
    int? id,
    _isc.UuidValue? clientId,
    String? ownerId,
    _isc.UuidValue? calibrationClientId = const _isc.$UndefinedUuidValue(),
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
        const _isc.$UndefinedList<_iurai6k7.RepRecord>(),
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LiftSessionImpl extends LiftSession {
  _LiftSessionImpl({
    int? id,
    required _isc.UuidValue clientId,
    required String ownerId,
    _isc.UuidValue? calibrationClientId,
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
  @_isc.useResult
  @override
  LiftSession copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? clientId,
    String? ownerId,
    _isc.UuidValue? calibrationClientId = const _isc.$UndefinedUuidValue(),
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
        const _isc.$UndefinedList<_iurai6k7.RepRecord>(),
  }) {
    return LiftSession(
      id: id is int? ? id : this.id,
      clientId: clientId ?? this.clientId,
      ownerId: ownerId ?? this.ownerId,
      calibrationClientId: calibrationClientId is _isc.UndefinedSentinel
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
      reps: reps is _isc.UndefinedSentinel
          ? this.reps?.map((e0) => e0.copyWith()).toList()
          : reps,
    );
  }
}
