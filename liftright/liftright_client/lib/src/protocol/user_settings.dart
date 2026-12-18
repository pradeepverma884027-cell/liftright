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

/// Per-user consent and data settings. Owner is the authenticated user identifier.
abstract class UserSettings
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  UserSettings._({
    this.id,
    required this.ownerId,
    bool? consentAggregates,
    bool? consentResearch,
    this.consentVersion,
    this.consentAt,
    int? retentionDays,
    this.teamId,
  }) : consentAggregates = consentAggregates ?? false,
       consentResearch = consentResearch ?? false,
       retentionDays = retentionDays ?? 90;

  factory UserSettings({
    int? id,
    required String ownerId,
    bool? consentAggregates,
    bool? consentResearch,
    String? consentVersion,
    DateTime? consentAt,
    int? retentionDays,
    int? teamId,
  }) = _UserSettingsImpl;

  factory UserSettings.fromJson(Map<String, dynamic> jsonSerialization) {
    return UserSettings(
      id: jsonSerialization['id'] as int?,
      ownerId: jsonSerialization['ownerId'] as String,
      consentAggregates: jsonSerialization['consentAggregates'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(
              jsonSerialization['consentAggregates'],
            ),
      consentResearch: jsonSerialization['consentResearch'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(
              jsonSerialization['consentResearch'],
            ),
      consentVersion: jsonSerialization['consentVersion'] as String?,
      consentAt: jsonSerialization['consentAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['consentAt']),
      retentionDays: jsonSerialization['retentionDays'] as int?,
      teamId: jsonSerialization['teamId'] as int?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String ownerId;

  /// Consent to include this user's summaries in team aggregates (k >= 5).
  bool consentAggregates;

  bool consentResearch;

  String? consentVersion;

  DateTime? consentAt;

  /// Sessions older than this are deleted by the retention job (B-06).
  int retentionDays;

  int? teamId;

  /// Returns a shallow copy of this [UserSettings]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  UserSettings copyWith({
    int? id,
    String? ownerId,
    bool? consentAggregates,
    bool? consentResearch,
    String? consentVersion,
    DateTime? consentAt = const _isc.$UndefinedDateTime(),
    int? retentionDays,
    int? teamId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UserSettings',
      if (id != null) 'id': id,
      'ownerId': ownerId,
      'consentAggregates': consentAggregates,
      'consentResearch': consentResearch,
      if (consentVersion != null) 'consentVersion': consentVersion,
      if (consentAt != null) 'consentAt': consentAt?.toJson(),
      'retentionDays': retentionDays,
      if (teamId != null) 'teamId': teamId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UserSettings',
      if (id != null) 'id': id,
      'ownerId': ownerId,
      'consentAggregates': consentAggregates,
      'consentResearch': consentResearch,
      if (consentVersion != null) 'consentVersion': consentVersion,
      if (consentAt != null) 'consentAt': consentAt?.toJson(),
      'retentionDays': retentionDays,
      if (teamId != null) 'teamId': teamId,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UserSettingsImpl extends UserSettings {
  _UserSettingsImpl({
    int? id,
    required String ownerId,
    bool? consentAggregates,
    bool? consentResearch,
    String? consentVersion,
    DateTime? consentAt,
    int? retentionDays,
    int? teamId,
  }) : super._(
         id: id,
         ownerId: ownerId,
         consentAggregates: consentAggregates,
         consentResearch: consentResearch,
         consentVersion: consentVersion,
         consentAt: consentAt,
         retentionDays: retentionDays,
         teamId: teamId,
       );

  /// Returns a shallow copy of this [UserSettings]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  UserSettings copyWith({
    Object? id = _Undefined,
    String? ownerId,
    bool? consentAggregates,
    bool? consentResearch,
    Object? consentVersion = _Undefined,
    DateTime? consentAt = const _isc.$UndefinedDateTime(),
    int? retentionDays,
    Object? teamId = _Undefined,
  }) {
    return UserSettings(
      id: id is int? ? id : this.id,
      ownerId: ownerId ?? this.ownerId,
      consentAggregates: consentAggregates ?? this.consentAggregates,
      consentResearch: consentResearch ?? this.consentResearch,
      consentVersion: consentVersion is String?
          ? consentVersion
          : this.consentVersion,
      consentAt: consentAt is _isc.UndefinedSentinel
          ? this.consentAt
          : consentAt,
      retentionDays: retentionDays ?? this.retentionDays,
      teamId: teamId is int? ? teamId : this.teamId,
    );
  }
}
