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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// Team aggregate (B-05). Only returned when cohort >= minCohort.
abstract class TeamAggregate
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TeamAggregate._({
    required this.teamId,
    required this.windowDays,
    required this.available,
    this.reason,
    required this.cohortSize,
    this.sessionCount,
    this.repCount,
    this.percentWithin,
    this.flexionFlagRate,
    this.twistFlagRate,
    this.lateralFlagRate,
    this.speedFlagRate,
    this.stoopFlagRate,
    this.awkwardShare,
    this.moderateShare,
  });

  factory TeamAggregate({
    required int teamId,
    required int windowDays,
    required bool available,
    String? reason,
    required int cohortSize,
    int? sessionCount,
    int? repCount,
    double? percentWithin,
    double? flexionFlagRate,
    double? twistFlagRate,
    double? lateralFlagRate,
    double? speedFlagRate,
    double? stoopFlagRate,
    double? awkwardShare,
    double? moderateShare,
  }) = _TeamAggregateImpl;

  factory TeamAggregate.fromJson(Map<String, dynamic> jsonSerialization) {
    return TeamAggregate(
      teamId: jsonSerialization['teamId'] as int,
      windowDays: jsonSerialization['windowDays'] as int,
      available: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['available'],
      ),
      reason: jsonSerialization['reason'] as String?,
      cohortSize: jsonSerialization['cohortSize'] as int,
      sessionCount: jsonSerialization['sessionCount'] as int?,
      repCount: jsonSerialization['repCount'] as int?,
      percentWithin: (jsonSerialization['percentWithin'] as num?)?.toDouble(),
      flexionFlagRate: (jsonSerialization['flexionFlagRate'] as num?)
          ?.toDouble(),
      twistFlagRate: (jsonSerialization['twistFlagRate'] as num?)?.toDouble(),
      lateralFlagRate: (jsonSerialization['lateralFlagRate'] as num?)
          ?.toDouble(),
      speedFlagRate: (jsonSerialization['speedFlagRate'] as num?)?.toDouble(),
      stoopFlagRate: (jsonSerialization['stoopFlagRate'] as num?)?.toDouble(),
      awkwardShare: (jsonSerialization['awkwardShare'] as num?)?.toDouble(),
      moderateShare: (jsonSerialization['moderateShare'] as num?)?.toDouble(),
    );
  }

  int teamId;

  int windowDays;

  bool available;

  /// Reason when not available, e.g. cohort too small.
  String? reason;

  int cohortSize;

  int? sessionCount;

  int? repCount;

  double? percentWithin;

  double? flexionFlagRate;

  double? twistFlagRate;

  double? lateralFlagRate;

  double? speedFlagRate;

  double? stoopFlagRate;

  double? awkwardShare;

  double? moderateShare;

  /// Returns a shallow copy of this [TeamAggregate]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TeamAggregate copyWith({
    int? teamId,
    int? windowDays,
    bool? available,
    String? reason,
    int? cohortSize,
    int? sessionCount,
    int? repCount,
    double? percentWithin,
    double? flexionFlagRate,
    double? twistFlagRate,
    double? lateralFlagRate,
    double? speedFlagRate,
    double? stoopFlagRate,
    double? awkwardShare,
    double? moderateShare,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TeamAggregate',
      'teamId': teamId,
      'windowDays': windowDays,
      'available': available,
      if (reason != null) 'reason': reason,
      'cohortSize': cohortSize,
      if (sessionCount != null) 'sessionCount': sessionCount,
      if (repCount != null) 'repCount': repCount,
      if (percentWithin != null) 'percentWithin': percentWithin,
      if (flexionFlagRate != null) 'flexionFlagRate': flexionFlagRate,
      if (twistFlagRate != null) 'twistFlagRate': twistFlagRate,
      if (lateralFlagRate != null) 'lateralFlagRate': lateralFlagRate,
      if (speedFlagRate != null) 'speedFlagRate': speedFlagRate,
      if (stoopFlagRate != null) 'stoopFlagRate': stoopFlagRate,
      if (awkwardShare != null) 'awkwardShare': awkwardShare,
      if (moderateShare != null) 'moderateShare': moderateShare,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TeamAggregate',
      'teamId': teamId,
      'windowDays': windowDays,
      'available': available,
      if (reason != null) 'reason': reason,
      'cohortSize': cohortSize,
      if (sessionCount != null) 'sessionCount': sessionCount,
      if (repCount != null) 'repCount': repCount,
      if (percentWithin != null) 'percentWithin': percentWithin,
      if (flexionFlagRate != null) 'flexionFlagRate': flexionFlagRate,
      if (twistFlagRate != null) 'twistFlagRate': twistFlagRate,
      if (lateralFlagRate != null) 'lateralFlagRate': lateralFlagRate,
      if (speedFlagRate != null) 'speedFlagRate': speedFlagRate,
      if (stoopFlagRate != null) 'stoopFlagRate': stoopFlagRate,
      if (awkwardShare != null) 'awkwardShare': awkwardShare,
      if (moderateShare != null) 'moderateShare': moderateShare,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TeamAggregateImpl extends TeamAggregate {
  _TeamAggregateImpl({
    required int teamId,
    required int windowDays,
    required bool available,
    String? reason,
    required int cohortSize,
    int? sessionCount,
    int? repCount,
    double? percentWithin,
    double? flexionFlagRate,
    double? twistFlagRate,
    double? lateralFlagRate,
    double? speedFlagRate,
    double? stoopFlagRate,
    double? awkwardShare,
    double? moderateShare,
  }) : super._(
         teamId: teamId,
         windowDays: windowDays,
         available: available,
         reason: reason,
         cohortSize: cohortSize,
         sessionCount: sessionCount,
         repCount: repCount,
         percentWithin: percentWithin,
         flexionFlagRate: flexionFlagRate,
         twistFlagRate: twistFlagRate,
         lateralFlagRate: lateralFlagRate,
         speedFlagRate: speedFlagRate,
         stoopFlagRate: stoopFlagRate,
         awkwardShare: awkwardShare,
         moderateShare: moderateShare,
       );

  /// Returns a shallow copy of this [TeamAggregate]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TeamAggregate copyWith({
    int? teamId,
    int? windowDays,
    bool? available,
    Object? reason = _Undefined,
    int? cohortSize,
    Object? sessionCount = _Undefined,
    Object? repCount = _Undefined,
    Object? percentWithin = _Undefined,
    Object? flexionFlagRate = _Undefined,
    Object? twistFlagRate = _Undefined,
    Object? lateralFlagRate = _Undefined,
    Object? speedFlagRate = _Undefined,
    Object? stoopFlagRate = _Undefined,
    Object? awkwardShare = _Undefined,
    Object? moderateShare = _Undefined,
  }) {
    return TeamAggregate(
      teamId: teamId ?? this.teamId,
      windowDays: windowDays ?? this.windowDays,
      available: available ?? this.available,
      reason: reason is String? ? reason : this.reason,
      cohortSize: cohortSize ?? this.cohortSize,
      sessionCount: sessionCount is int? ? sessionCount : this.sessionCount,
      repCount: repCount is int? ? repCount : this.repCount,
      percentWithin: percentWithin is double?
          ? percentWithin
          : this.percentWithin,
      flexionFlagRate: flexionFlagRate is double?
          ? flexionFlagRate
          : this.flexionFlagRate,
      twistFlagRate: twistFlagRate is double?
          ? twistFlagRate
          : this.twistFlagRate,
      lateralFlagRate: lateralFlagRate is double?
          ? lateralFlagRate
          : this.lateralFlagRate,
      speedFlagRate: speedFlagRate is double?
          ? speedFlagRate
          : this.speedFlagRate,
      stoopFlagRate: stoopFlagRate is double?
          ? stoopFlagRate
          : this.stoopFlagRate,
      awkwardShare: awkwardShare is double? ? awkwardShare : this.awkwardShare,
      moderateShare: moderateShare is double?
          ? moderateShare
          : this.moderateShare,
    );
  }
}
