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

/// Camera calibration (neutral standing reference). Geometry only: no image
/// or keypoints are uploaded. Client generates clientId.
abstract class CalibrationProfile
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CalibrationProfile._({
    this.id,
    required this.clientId,
    required this.ownerId,
    required this.view,
    required this.facing,
    required this.uprightDeg,
    required this.shoulderTorsoRatio,
    required this.hipTorsoRatio,
    required this.twistOffsetDeg,
    required this.meanLikelihood,
    required this.createdAt,
  });

  factory CalibrationProfile({
    int? id,
    required _isc.UuidValue clientId,
    required String ownerId,
    required String view,
    required int facing,
    required double uprightDeg,
    required double shoulderTorsoRatio,
    required double hipTorsoRatio,
    required double twistOffsetDeg,
    required double meanLikelihood,
    required DateTime createdAt,
  }) = _CalibrationProfileImpl;

  factory CalibrationProfile.fromJson(Map<String, dynamic> jsonSerialization) {
    return CalibrationProfile(
      id: jsonSerialization['id'] as int?,
      clientId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['clientId'],
      ),
      ownerId: jsonSerialization['ownerId'] as String,
      view: jsonSerialization['view'] as String,
      facing: jsonSerialization['facing'] as int,
      uprightDeg: (jsonSerialization['uprightDeg'] as num).toDouble(),
      shoulderTorsoRatio: (jsonSerialization['shoulderTorsoRatio'] as num)
          .toDouble(),
      hipTorsoRatio: (jsonSerialization['hipTorsoRatio'] as num).toDouble(),
      twistOffsetDeg: (jsonSerialization['twistOffsetDeg'] as num).toDouble(),
      meanLikelihood: (jsonSerialization['meanLikelihood'] as num).toDouble(),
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

  /// side | front
  String view;

  /// +1 lifter faces image-right, -1 image-left (side view)
  int facing;

  double uprightDeg;

  double shoulderTorsoRatio;

  double hipTorsoRatio;

  double twistOffsetDeg;

  double meanLikelihood;

  DateTime createdAt;

  /// Returns a shallow copy of this [CalibrationProfile]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CalibrationProfile copyWith({
    int? id,
    _isc.UuidValue? clientId,
    String? ownerId,
    String? view,
    int? facing,
    double? uprightDeg,
    double? shoulderTorsoRatio,
    double? hipTorsoRatio,
    double? twistOffsetDeg,
    double? meanLikelihood,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CalibrationProfile',
      if (id != null) 'id': id,
      'clientId': clientId.toJson(),
      'ownerId': ownerId,
      'view': view,
      'facing': facing,
      'uprightDeg': uprightDeg,
      'shoulderTorsoRatio': shoulderTorsoRatio,
      'hipTorsoRatio': hipTorsoRatio,
      'twistOffsetDeg': twistOffsetDeg,
      'meanLikelihood': meanLikelihood,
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
      'view': view,
      'facing': facing,
      'uprightDeg': uprightDeg,
      'shoulderTorsoRatio': shoulderTorsoRatio,
      'hipTorsoRatio': hipTorsoRatio,
      'twistOffsetDeg': twistOffsetDeg,
      'meanLikelihood': meanLikelihood,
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
    required String view,
    required int facing,
    required double uprightDeg,
    required double shoulderTorsoRatio,
    required double hipTorsoRatio,
    required double twistOffsetDeg,
    required double meanLikelihood,
    required DateTime createdAt,
  }) : super._(
         id: id,
         clientId: clientId,
         ownerId: ownerId,
         view: view,
         facing: facing,
         uprightDeg: uprightDeg,
         shoulderTorsoRatio: shoulderTorsoRatio,
         hipTorsoRatio: hipTorsoRatio,
         twistOffsetDeg: twistOffsetDeg,
         meanLikelihood: meanLikelihood,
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
    String? view,
    int? facing,
    double? uprightDeg,
    double? shoulderTorsoRatio,
    double? hipTorsoRatio,
    double? twistOffsetDeg,
    double? meanLikelihood,
    DateTime? createdAt,
  }) {
    return CalibrationProfile(
      id: id is int? ? id : this.id,
      clientId: clientId ?? this.clientId,
      ownerId: ownerId ?? this.ownerId,
      view: view ?? this.view,
      facing: facing ?? this.facing,
      uprightDeg: uprightDeg ?? this.uprightDeg,
      shoulderTorsoRatio: shoulderTorsoRatio ?? this.shoulderTorsoRatio,
      hipTorsoRatio: hipTorsoRatio ?? this.hipTorsoRatio,
      twistOffsetDeg: twistOffsetDeg ?? this.twistOffsetDeg,
      meanLikelihood: meanLikelihood ?? this.meanLikelihood,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
