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

/// Returned once when a share grant or team is created.
abstract class CreatedWithCode
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CreatedWithCode._({
    required this.id,
    required this.code,
    this.expiresAt,
  });

  factory CreatedWithCode({
    required int id,
    required String code,
    DateTime? expiresAt,
  }) = _CreatedWithCodeImpl;

  factory CreatedWithCode.fromJson(Map<String, dynamic> jsonSerialization) {
    return CreatedWithCode(
      id: jsonSerialization['id'] as int,
      code: jsonSerialization['code'] as String,
      expiresAt: jsonSerialization['expiresAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['expiresAt']),
    );
  }

  int id;

  String code;

  DateTime? expiresAt;

  /// Returns a shallow copy of this [CreatedWithCode]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CreatedWithCode copyWith({
    int? id,
    String? code,
    DateTime? expiresAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CreatedWithCode',
      'id': id,
      'code': code,
      if (expiresAt != null) 'expiresAt': expiresAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CreatedWithCode',
      'id': id,
      'code': code,
      if (expiresAt != null) 'expiresAt': expiresAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CreatedWithCodeImpl extends CreatedWithCode {
  _CreatedWithCodeImpl({
    required int id,
    required String code,
    DateTime? expiresAt,
  }) : super._(
         id: id,
         code: code,
         expiresAt: expiresAt,
       );

  /// Returns a shallow copy of this [CreatedWithCode]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CreatedWithCode copyWith({
    int? id,
    String? code,
    DateTime? expiresAt = const _isc.$UndefinedDateTime(),
  }) {
    return CreatedWithCode(
      id: id ?? this.id,
      code: code ?? this.code,
      expiresAt: expiresAt is _isc.UndefinedSentinel
          ? this.expiresAt
          : expiresAt,
    );
  }
}
