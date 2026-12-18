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

/// Worker-controlled share with a coach/physio (B-04). Redeemed with a one-time code.
abstract class ShareGrant
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ShareGrant._({
    this.id,
    required this.ownerId,
    this.granteeId,
    required this.scope,
    required this.createdAt,
    required this.expiresAt,
    this.revokedAt,
  });

  factory ShareGrant({
    int? id,
    required String ownerId,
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
      granteeId: jsonSerialization['granteeId'] as String?,
      scope: jsonSerialization['scope'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      expiresAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
      revokedAt: jsonSerialization['revokedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['revokedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String ownerId;

  String? granteeId;

  /// summary | sessions
  String scope;

  DateTime createdAt;

  DateTime expiresAt;

  DateTime? revokedAt;

  /// Returns a shallow copy of this [ShareGrant]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ShareGrant copyWith({
    int? id,
    String? ownerId,
    String? granteeId,
    String? scope,
    DateTime? createdAt,
    DateTime? expiresAt,
    DateTime? revokedAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ShareGrantImpl extends ShareGrant {
  _ShareGrantImpl({
    int? id,
    required String ownerId,
    String? granteeId,
    required String scope,
    required DateTime createdAt,
    required DateTime expiresAt,
    DateTime? revokedAt,
  }) : super._(
         id: id,
         ownerId: ownerId,
         granteeId: granteeId,
         scope: scope,
         createdAt: createdAt,
         expiresAt: expiresAt,
         revokedAt: revokedAt,
       );

  /// Returns a shallow copy of this [ShareGrant]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ShareGrant copyWith({
    Object? id = _Undefined,
    String? ownerId,
    Object? granteeId = _Undefined,
    String? scope,
    DateTime? createdAt,
    DateTime? expiresAt,
    DateTime? revokedAt = const _isc.$UndefinedDateTime(),
  }) {
    return ShareGrant(
      id: id is int? ? id : this.id,
      ownerId: ownerId ?? this.ownerId,
      granteeId: granteeId is String? ? granteeId : this.granteeId,
      scope: scope ?? this.scope,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      revokedAt: revokedAt is _isc.UndefinedSentinel
          ? this.revokedAt
          : revokedAt,
    );
  }
}
