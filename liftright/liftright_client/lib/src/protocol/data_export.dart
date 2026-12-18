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
import 'calibration_profile.dart' as _ikb30yzz;
import 'lift_session.dart' as _ik2vgyss;
import 'share_grant.dart' as _ix6ekk0g;
import 'user_settings.dart' as _iy88a0nt;

abstract class DataExport
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DataExport._({
    required this.settings,
    required this.sessions,
    required this.calibrations,
    required this.grants,
  });

  factory DataExport({
    required _iy88a0nt.UserSettings settings,
    required List<_ik2vgyss.LiftSession> sessions,
    required List<_ikb30yzz.CalibrationProfile> calibrations,
    required List<_ix6ekk0g.ShareGrant> grants,
  }) = _DataExportImpl;

  factory DataExport.fromJson(Map<String, dynamic> jsonSerialization) {
    return DataExport(
      settings: _i08izpn4.Protocol().deserialize<_iy88a0nt.UserSettings>(
        jsonSerialization['settings'],
      ),
      sessions: _i08izpn4.Protocol().deserialize<List<_ik2vgyss.LiftSession>>(
        jsonSerialization['sessions'],
      ),
      calibrations: _i08izpn4.Protocol()
          .deserialize<List<_ikb30yzz.CalibrationProfile>>(
            jsonSerialization['calibrations'],
          ),
      grants: _i08izpn4.Protocol().deserialize<List<_ix6ekk0g.ShareGrant>>(
        jsonSerialization['grants'],
      ),
    );
  }

  _iy88a0nt.UserSettings settings;

  List<_ik2vgyss.LiftSession> sessions;

  List<_ikb30yzz.CalibrationProfile> calibrations;

  List<_ix6ekk0g.ShareGrant> grants;

  /// Returns a shallow copy of this [DataExport]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DataExport copyWith({
    _iy88a0nt.UserSettings? settings,
    List<_ik2vgyss.LiftSession>? sessions,
    List<_ikb30yzz.CalibrationProfile>? calibrations,
    List<_ix6ekk0g.ShareGrant>? grants,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DataExport',
      'settings': settings.toJson(),
      'sessions': sessions.toJson(valueToJson: (v) => v.toJson()),
      'calibrations': calibrations.toJson(valueToJson: (v) => v.toJson()),
      'grants': grants.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DataExport',
      'settings': settings.toJsonForProtocol(),
      'sessions': sessions.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'calibrations': calibrations.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'grants': grants.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _DataExportImpl extends DataExport {
  _DataExportImpl({
    required _iy88a0nt.UserSettings settings,
    required List<_ik2vgyss.LiftSession> sessions,
    required List<_ikb30yzz.CalibrationProfile> calibrations,
    required List<_ix6ekk0g.ShareGrant> grants,
  }) : super._(
         settings: settings,
         sessions: sessions,
         calibrations: calibrations,
         grants: grants,
       );

  /// Returns a shallow copy of this [DataExport]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DataExport copyWith({
    _iy88a0nt.UserSettings? settings,
    List<_ik2vgyss.LiftSession>? sessions,
    List<_ikb30yzz.CalibrationProfile>? calibrations,
    List<_ix6ekk0g.ShareGrant>? grants,
  }) {
    return DataExport(
      settings: settings ?? this.settings.copyWith(),
      sessions: sessions ?? this.sessions.map((e0) => e0.copyWith()).toList(),
      calibrations:
          calibrations ?? this.calibrations.map((e0) => e0.copyWith()).toList(),
      grants: grants ?? this.grants.map((e0) => e0.copyWith()).toList(),
    );
  }
}
