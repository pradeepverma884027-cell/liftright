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

abstract class SensorPair
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SensorPair._({
    this.id,
    required this.ownerId,
    required this.thoraxId,
    required this.pelvisId,
    this.firmware,
    required this.createdAt,
  });

  factory SensorPair({
    int? id,
    required String ownerId,
    required String thoraxId,
    required String pelvisId,
    String? firmware,
    required DateTime createdAt,
  }) = _SensorPairImpl;

  factory SensorPair.fromJson(Map<String, dynamic> jsonSerialization) {
    return SensorPair(
      id: jsonSerialization['id'] as int?,
      ownerId: jsonSerialization['ownerId'] as String,
      thoraxId: jsonSerialization['thoraxId'] as String,
      pelvisId: jsonSerialization['pelvisId'] as String,
      firmware: jsonSerialization['firmware'] as String?,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String ownerId;

  String thoraxId;

  String pelvisId;

  String? firmware;

  DateTime createdAt;

  /// Returns a shallow copy of this [SensorPair]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SensorPair copyWith({
    int? id,
    String? ownerId,
    String? thoraxId,
    String? pelvisId,
    String? firmware,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SensorPair',
      if (id != null) 'id': id,
      'ownerId': ownerId,
      'thoraxId': thoraxId,
      'pelvisId': pelvisId,
      if (firmware != null) 'firmware': firmware,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SensorPair',
      if (id != null) 'id': id,
      'ownerId': ownerId,
      'thoraxId': thoraxId,
      'pelvisId': pelvisId,
      if (firmware != null) 'firmware': firmware,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SensorPairImpl extends SensorPair {
  _SensorPairImpl({
    int? id,
    required String ownerId,
    required String thoraxId,
    required String pelvisId,
    String? firmware,
    required DateTime createdAt,
  }) : super._(
         id: id,
         ownerId: ownerId,
         thoraxId: thoraxId,
         pelvisId: pelvisId,
         firmware: firmware,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [SensorPair]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SensorPair copyWith({
    Object? id = _Undefined,
    String? ownerId,
    String? thoraxId,
    String? pelvisId,
    Object? firmware = _Undefined,
    DateTime? createdAt,
  }) {
    return SensorPair(
      id: id is int? ? id : this.id,
      ownerId: ownerId ?? this.ownerId,
      thoraxId: thoraxId ?? this.thoraxId,
      pelvisId: pelvisId ?? this.pelvisId,
      firmware: firmware is String? ? firmware : this.firmware,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
