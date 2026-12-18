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

/// Calibration used by sessions (PRD §09). Client generates clientId.
abstract class CalibrationProfile
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CalibrationProfile._({
    this.id,
    required this.clientId,
    required this.ownerId,
    this.sensorPairId,
    required this.thoraxBias,
    required this.pelvisBias,
    required this.thoraxMount,
    required this.pelvisMount,
    required this.thoraxGyroNoiseDps,
    required this.pelvisGyroNoiseDps,
    required this.headingResolved,
    required this.createdAt,
  });

  factory CalibrationProfile({
    int? id,
    required _isc.UuidValue clientId,
    required String ownerId,
    int? sensorPairId,
    required List<double> thoraxBias,
    required List<double> pelvisBias,
    required List<double> thoraxMount,
    required List<double> pelvisMount,
    required double thoraxGyroNoiseDps,
    required double pelvisGyroNoiseDps,
    required bool headingResolved,
    required DateTime createdAt,
  }) = _CalibrationProfileImpl;

  factory CalibrationProfile.fromJson(Map<String, dynamic> jsonSerialization) {
    return CalibrationProfile(
      id: jsonSerialization['id'] as int?,
      clientId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['clientId'],
      ),
      ownerId: jsonSerialization['ownerId'] as String,
      sensorPairId: jsonSerialization['sensorPairId'] as int?,
      thoraxBias: _i08izpn4.Protocol().deserialize<List<double>>(
        jsonSerialization['thoraxBias'],
      ),
      pelvisBias: _i08izpn4.Protocol().deserialize<List<double>>(
        jsonSerialization['pelvisBias'],
      ),
      thoraxMount: _i08izpn4.Protocol().deserialize<List<double>>(
        jsonSerialization['thoraxMount'],
      ),
      pelvisMount: _i08izpn4.Protocol().deserialize<List<double>>(
        jsonSerialization['pelvisMount'],
      ),
      thoraxGyroNoiseDps: (jsonSerialization['thoraxGyroNoiseDps'] as num)
          .toDouble(),
      pelvisGyroNoiseDps: (jsonSerialization['pelvisGyroNoiseDps'] as num)
          .toDouble(),
      headingResolved: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['headingResolved'],
      ),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  _isc.UuidValue clientId;

  String ownerId;

  int? sensorPairId;

  List<double> thoraxBias;

  List<double> pelvisBias;

  List<double> thoraxMount;

  List<double> pelvisMount;

  double thoraxGyroNoiseDps;

  double pelvisGyroNoiseDps;

  bool headingResolved;

  DateTime createdAt;

  /// Returns a shallow copy of this [CalibrationProfile]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CalibrationProfile copyWith({
    int? id,
    _isc.UuidValue? clientId,
    String? ownerId,
    int? sensorPairId,
    List<double>? thoraxBias,
    List<double>? pelvisBias,
    List<double>? thoraxMount,
    List<double>? pelvisMount,
    double? thoraxGyroNoiseDps,
    double? pelvisGyroNoiseDps,
    bool? headingResolved,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CalibrationProfile',
      if (id != null) 'id': id,
      'clientId': clientId.toJson(),
      'ownerId': ownerId,
      if (sensorPairId != null) 'sensorPairId': sensorPairId,
      'thoraxBias': thoraxBias.toJson(),
      'pelvisBias': pelvisBias.toJson(),
      'thoraxMount': thoraxMount.toJson(),
      'pelvisMount': pelvisMount.toJson(),
      'thoraxGyroNoiseDps': thoraxGyroNoiseDps,
      'pelvisGyroNoiseDps': pelvisGyroNoiseDps,
      'headingResolved': headingResolved,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CalibrationProfile',
      if (id != null) 'id': id,
      'clientId': clientId.toJson(),
      'ownerId': ownerId,
      if (sensorPairId != null) 'sensorPairId': sensorPairId,
      'thoraxBias': thoraxBias.toJson(),
      'pelvisBias': pelvisBias.toJson(),
      'thoraxMount': thoraxMount.toJson(),
      'pelvisMount': pelvisMount.toJson(),
      'thoraxGyroNoiseDps': thoraxGyroNoiseDps,
      'pelvisGyroNoiseDps': pelvisGyroNoiseDps,
      'headingResolved': headingResolved,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CalibrationProfileImpl extends CalibrationProfile {
  _CalibrationProfileImpl({
    int? id,
    required _isc.UuidValue clientId,
    required String ownerId,
    int? sensorPairId,
    required List<double> thoraxBias,
    required List<double> pelvisBias,
    required List<double> thoraxMount,
    required List<double> pelvisMount,
    required double thoraxGyroNoiseDps,
    required double pelvisGyroNoiseDps,
    required bool headingResolved,
    required DateTime createdAt,
  }) : super._(
         id: id,
         clientId: clientId,
         ownerId: ownerId,
         sensorPairId: sensorPairId,
         thoraxBias: thoraxBias,
         pelvisBias: pelvisBias,
         thoraxMount: thoraxMount,
         pelvisMount: pelvisMount,
         thoraxGyroNoiseDps: thoraxGyroNoiseDps,
         pelvisGyroNoiseDps: pelvisGyroNoiseDps,
         headingResolved: headingResolved,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [CalibrationProfile]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CalibrationProfile copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? clientId,
    String? ownerId,
    Object? sensorPairId = _Undefined,
    List<double>? thoraxBias,
    List<double>? pelvisBias,
    List<double>? thoraxMount,
    List<double>? pelvisMount,
    double? thoraxGyroNoiseDps,
    double? pelvisGyroNoiseDps,
    bool? headingResolved,
    DateTime? createdAt,
  }) {
    return CalibrationProfile(
      id: id is int? ? id : this.id,
      clientId: clientId ?? this.clientId,
      ownerId: ownerId ?? this.ownerId,
      sensorPairId: sensorPairId is int? ? sensorPairId : this.sensorPairId,
      thoraxBias: thoraxBias ?? this.thoraxBias.map((e0) => e0).toList(),
      pelvisBias: pelvisBias ?? this.pelvisBias.map((e0) => e0).toList(),
      thoraxMount: thoraxMount ?? this.thoraxMount.map((e0) => e0).toList(),
      pelvisMount: pelvisMount ?? this.pelvisMount.map((e0) => e0).toList(),
      thoraxGyroNoiseDps: thoraxGyroNoiseDps ?? this.thoraxGyroNoiseDps,
      pelvisGyroNoiseDps: pelvisGyroNoiseDps ?? this.pelvisGyroNoiseDps,
      headingResolved: headingResolved ?? this.headingResolved,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
