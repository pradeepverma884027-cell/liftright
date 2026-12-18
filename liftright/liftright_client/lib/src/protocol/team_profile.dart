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

abstract class TeamProfile
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TeamProfile._({
    required this.teamId,
    required this.name,
    required this.version,
    this.flexion,
    this.twist,
    this.lateral,
    this.speed,
  });

  factory TeamProfile({
    required int teamId,
    required String name,
    required int version,
    double? flexion,
    double? twist,
    double? lateral,
    double? speed,
  }) = _TeamProfileImpl;

  factory TeamProfile.fromJson(Map<String, dynamic> jsonSerialization) {
    return TeamProfile(
      teamId: jsonSerialization['teamId'] as int,
      name: jsonSerialization['name'] as String,
      version: jsonSerialization['version'] as int,
      flexion: (jsonSerialization['flexion'] as num?)?.toDouble(),
      twist: (jsonSerialization['twist'] as num?)?.toDouble(),
      lateral: (jsonSerialization['lateral'] as num?)?.toDouble(),
      speed: (jsonSerialization['speed'] as num?)?.toDouble(),
    );
  }

  int teamId;

  String name;

  int version;

  double? flexion;

  double? twist;

  double? lateral;

  double? speed;

  /// Returns a shallow copy of this [TeamProfile]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TeamProfile copyWith({
    int? teamId,
    String? name,
    int? version,
    double? flexion,
    double? twist,
    double? lateral,
    double? speed,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TeamProfile',
      'teamId': teamId,
      'name': name,
      'version': version,
      if (flexion != null) 'flexion': flexion,
      if (twist != null) 'twist': twist,
      if (lateral != null) 'lateral': lateral,
      if (speed != null) 'speed': speed,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TeamProfile',
      'teamId': teamId,
      'name': name,
      'version': version,
      if (flexion != null) 'flexion': flexion,
      if (twist != null) 'twist': twist,
      if (lateral != null) 'lateral': lateral,
      if (speed != null) 'speed': speed,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TeamProfileImpl extends TeamProfile {
  _TeamProfileImpl({
    required int teamId,
    required String name,
    required int version,
    double? flexion,
    double? twist,
    double? lateral,
    double? speed,
  }) : super._(
         teamId: teamId,
         name: name,
         version: version,
         flexion: flexion,
         twist: twist,
         lateral: lateral,
         speed: speed,
       );

  /// Returns a shallow copy of this [TeamProfile]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TeamProfile copyWith({
    int? teamId,
    String? name,
    int? version,
    Object? flexion = _Undefined,
    Object? twist = _Undefined,
    Object? lateral = _Undefined,
    Object? speed = _Undefined,
  }) {
    return TeamProfile(
      teamId: teamId ?? this.teamId,
      name: name ?? this.name,
      version: version ?? this.version,
      flexion: flexion is double? ? flexion : this.flexion,
      twist: twist is double? ? twist : this.twist,
      lateral: lateral is double? ? lateral : this.lateral,
      speed: speed is double? ? speed : this.speed,
    );
  }
}
