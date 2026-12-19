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
import 'lift_session.dart' as _ik2vgyss;

abstract class RepRecord
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RepRecord._({
    this.id,
    required this.liftSessionId,
    this.liftSession,
    required this.idx,
    required this.startMs,
    required this.durationMs,
    required this.peakFlexion,
    required this.peakTwist,
    this.peakLateral,
    required this.peakSpeed,
    this.peakKneeFlexion,
    required this.flags,
  });

  factory RepRecord({
    int? id,
    required int liftSessionId,
    _ik2vgyss.LiftSession? liftSession,
    required int idx,
    required int startMs,
    required int durationMs,
    required double peakFlexion,
    required double peakTwist,
    double? peakLateral,
    required double peakSpeed,
    double? peakKneeFlexion,
    required List<String> flags,
  }) = _RepRecordImpl;

  factory RepRecord.fromJson(Map<String, dynamic> jsonSerialization) {
    return RepRecord(
      id: jsonSerialization['id'] as int?,
      liftSessionId: jsonSerialization['liftSessionId'] as int,
      liftSession: jsonSerialization['liftSession'] == null
          ? null
          : _i08izpn4.Protocol().deserialize<_ik2vgyss.LiftSession>(
              jsonSerialization['liftSession'],
            ),
      idx: jsonSerialization['idx'] as int,
      startMs: jsonSerialization['startMs'] as int,
      durationMs: jsonSerialization['durationMs'] as int,
      peakFlexion: (jsonSerialization['peakFlexion'] as num).toDouble(),
      peakTwist: (jsonSerialization['peakTwist'] as num).toDouble(),
      peakLateral: (jsonSerialization['peakLateral'] as num?)?.toDouble(),
      peakSpeed: (jsonSerialization['peakSpeed'] as num).toDouble(),
      peakKneeFlexion: (jsonSerialization['peakKneeFlexion'] as num?)
          ?.toDouble(),
      flags: _i08izpn4.Protocol().deserialize<List<String>>(
        jsonSerialization['flags'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int liftSessionId;

  _ik2vgyss.LiftSession? liftSession;

  int idx;

  int startMs;

  int durationMs;

  /// Trunk inclination, degrees.
  double peakFlexion;

  double peakTwist;

  /// Null when the camera view can't measure it (side bend: front view only).
  double? peakLateral;

  double peakSpeed;

  /// Knee bend at the deepest point (side view only).
  double? peakKneeFlexion;

  List<String> flags;

  /// Returns a shallow copy of this [RepRecord]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RepRecord copyWith({
    int? id,
    int? liftSessionId,
    _ik2vgyss.LiftSession? liftSession =
        const _UndefinedRepRecord$liftSession(),
    int? idx,
    int? startMs,
    int? durationMs,
    double? peakFlexion,
    double? peakTwist,
    double? peakLateral,
    double? peakSpeed,
    double? peakKneeFlexion,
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
      'peakFlexion': peakFlexion,
      'peakTwist': peakTwist,
      if (peakLateral != null) 'peakLateral': peakLateral,
      'peakSpeed': peakSpeed,
      if (peakKneeFlexion != null) 'peakKneeFlexion': peakKneeFlexion,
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
      'peakFlexion': peakFlexion,
      'peakTwist': peakTwist,
      if (peakLateral != null) 'peakLateral': peakLateral,
      'peakSpeed': peakSpeed,
      if (peakKneeFlexion != null) 'peakKneeFlexion': peakKneeFlexion,
      'flags': flags.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedRepRecord$liftSession extends _isc.UndefinedSentinel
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
    required double peakFlexion,
    required double peakTwist,
    double? peakLateral,
    required double peakSpeed,
    double? peakKneeFlexion,
    required List<String> flags,
  }) : super._(
         id: id,
         liftSessionId: liftSessionId,
         liftSession: liftSession,
         idx: idx,
         startMs: startMs,
         durationMs: durationMs,
         peakFlexion: peakFlexion,
         peakTwist: peakTwist,
         peakLateral: peakLateral,
         peakSpeed: peakSpeed,
         peakKneeFlexion: peakKneeFlexion,
         flags: flags,
       );

  /// Returns a shallow copy of this [RepRecord]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RepRecord copyWith({
    Object? id = _Undefined,
    int? liftSessionId,
    _ik2vgyss.LiftSession? liftSession =
        const _UndefinedRepRecord$liftSession(),
    int? idx,
    int? startMs,
    int? durationMs,
    double? peakFlexion,
    double? peakTwist,
    Object? peakLateral = _Undefined,
    double? peakSpeed,
    Object? peakKneeFlexion = _Undefined,
    List<String>? flags,
  }) {
    return RepRecord(
      id: id is int? ? id : this.id,
      liftSessionId: liftSessionId ?? this.liftSessionId,
      liftSession: liftSession is _isc.UndefinedSentinel
          ? this.liftSession?.copyWith()
          : liftSession,
      idx: idx ?? this.idx,
      startMs: startMs ?? this.startMs,
      durationMs: durationMs ?? this.durationMs,
      peakFlexion: peakFlexion ?? this.peakFlexion,
      peakTwist: peakTwist ?? this.peakTwist,
      peakLateral: peakLateral is double? ? peakLateral : this.peakLateral,
      peakSpeed: peakSpeed ?? this.peakSpeed,
      peakKneeFlexion: peakKneeFlexion is double?
          ? peakKneeFlexion
          : this.peakKneeFlexion,
      flags: flags ?? this.flags.map((e0) => e0).toList(),
    );
  }
}
