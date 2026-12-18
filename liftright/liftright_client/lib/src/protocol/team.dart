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

/// A site/team. The admin sees aggregates only, never individuals (B-05).
abstract class Team
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Team._({
    this.id,
    required this.name,
    required this.adminId,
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
      profileFlexion: (jsonSerialization['profileFlexion'] as num?)?.toDouble(),
      profileTwist: (jsonSerialization['profileTwist'] as num?)?.toDouble(),
      profileLateral: (jsonSerialization['profileLateral'] as num?)?.toDouble(),
      profileSpeed: (jsonSerialization['profileSpeed'] as num?)?.toDouble(),
      profileVersion: jsonSerialization['profileVersion'] as int?,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String name;

  String adminId;

  /// Optional threshold profile published by the admin (B-07); workers must accept.
  double? profileFlexion;

  double? profileTwist;

  double? profileLateral;

  double? profileSpeed;

  int profileVersion;

  DateTime createdAt;

  /// Returns a shallow copy of this [Team]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Team copyWith({
    int? id,
    String? name,
    String? adminId,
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TeamImpl extends Team {
  _TeamImpl({
    int? id,
    required String name,
    required String adminId,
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
         profileFlexion: profileFlexion,
         profileTwist: profileTwist,
         profileLateral: profileLateral,
         profileSpeed: profileSpeed,
         profileVersion: profileVersion,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Team]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Team copyWith({
    Object? id = _Undefined,
    String? name,
    String? adminId,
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
