/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:liftright_client/src/protocol/lift_session.dart' as _ixvababj;
import 'package:liftright_client/src/protocol/share_grant.dart' as _izwxegp0;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'calibration_profile.dart' as _ikb30yzz;
import 'created_with_code.dart' as _iz86k848;
import 'data_export.dart' as _ihhublgx;
import 'lift_right_exception.dart' as _iets3626;
import 'lift_session.dart' as _ik2vgyss;
import 'rep_record.dart' as _iurai6k7;
import 'sensor_pair.dart' as _i5vkjsor;
import 'share_grant.dart' as _ix6ekk0g;
import 'team.dart' as _iigd95ic;
import 'team_aggregate.dart' as _ifi02tl5;
import 'team_profile.dart' as _ieh36xwc;
import 'user_settings.dart' as _iy88a0nt;
export 'calibration_profile.dart';
export 'created_with_code.dart';
export 'data_export.dart';
export 'lift_right_exception.dart';
export 'lift_session.dart';
export 'rep_record.dart';
export 'sensor_pair.dart';
export 'share_grant.dart';
export 'team.dart';
export 'team_aggregate.dart';
export 'team_profile.dart';
export 'user_settings.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_ikb30yzz.CalibrationProfile>,
          _isc.getType<_iz86k848.CreatedWithCode>,
          _isc.getType<_ihhublgx.DataExport>,
          _isc.getType<_iets3626.LiftRightException>,
          _isc.getType<_ik2vgyss.LiftSession>,
          _isc.getType<_iurai6k7.RepRecord>,
          _isc.getType<_i5vkjsor.SensorPair>,
          _isc.getType<_ix6ekk0g.ShareGrant>,
          _isc.getType<_iigd95ic.Team>,
          _isc.getType<_ifi02tl5.TeamAggregate>,
          _isc.getType<_ieh36xwc.TeamProfile>,
          _isc.getType<_iy88a0nt.UserSettings>,
          _isc.getType<_ikb30yzz.CalibrationProfile?>,
          _isc.getType<_iz86k848.CreatedWithCode?>,
          _isc.getType<_ihhublgx.DataExport?>,
          _isc.getType<_iets3626.LiftRightException?>,
          _isc.getType<_ik2vgyss.LiftSession?>,
          _isc.getType<_iurai6k7.RepRecord?>,
          _isc.getType<_i5vkjsor.SensorPair?>,
          _isc.getType<_ix6ekk0g.ShareGrant?>,
          _isc.getType<_iigd95ic.Team?>,
          _isc.getType<_ifi02tl5.TeamAggregate?>,
          _isc.getType<_ieh36xwc.TeamProfile?>,
          _isc.getType<_iy88a0nt.UserSettings?>,
          _isc.getType<List<double>>,
          _isc.getType<List<_ik2vgyss.LiftSession>>,
          _isc.getType<List<_ikb30yzz.CalibrationProfile>>,
          _isc.getType<List<_ix6ekk0g.ShareGrant>>,
          _isc.getType<List<String>>,
          _isc.getType<List<_iurai6k7.RepRecord>>,
          _isc.getType<List<_iurai6k7.RepRecord>?>,
          _isc.getType<List<_ixvababj.LiftSession>>,
          _isc.getType<List<_izwxegp0.ShareGrant>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'CalibrationProfile',
          'CreatedWithCode',
          'DataExport',
          'LiftRightException',
          'LiftSession',
          'RepRecord',
          'SensorPair',
          'ShareGrant',
          'Team',
          'TeamAggregate',
          'TeamProfile',
          'UserSettings',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _ikb30yzz.CalibrationProfile) {
      return _ikb30yzz.CalibrationProfile.fromJson(data) as T;
    }
    if (t == _iz86k848.CreatedWithCode) {
      return _iz86k848.CreatedWithCode.fromJson(data) as T;
    }
    if (t == _ihhublgx.DataExport) {
      return _ihhublgx.DataExport.fromJson(data) as T;
    }
    if (t == _iets3626.LiftRightException) {
      return _iets3626.LiftRightException.fromJson(data) as T;
    }
    if (t == _ik2vgyss.LiftSession) {
      return _ik2vgyss.LiftSession.fromJson(data) as T;
    }
    if (t == _iurai6k7.RepRecord) {
      return _iurai6k7.RepRecord.fromJson(data) as T;
    }
    if (t == _i5vkjsor.SensorPair) {
      return _i5vkjsor.SensorPair.fromJson(data) as T;
    }
    if (t == _ix6ekk0g.ShareGrant) {
      return _ix6ekk0g.ShareGrant.fromJson(data) as T;
    }
    if (t == _iigd95ic.Team) {
      return _iigd95ic.Team.fromJson(data) as T;
    }
    if (t == _ifi02tl5.TeamAggregate) {
      return _ifi02tl5.TeamAggregate.fromJson(data) as T;
    }
    if (t == _ieh36xwc.TeamProfile) {
      return _ieh36xwc.TeamProfile.fromJson(data) as T;
    }
    if (t == _iy88a0nt.UserSettings) {
      return _iy88a0nt.UserSettings.fromJson(data) as T;
    }
    if (t == _isc.getType<_ikb30yzz.CalibrationProfile?>()) {
      return (data != null ? _ikb30yzz.CalibrationProfile.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iz86k848.CreatedWithCode?>()) {
      return (data != null ? _iz86k848.CreatedWithCode.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ihhublgx.DataExport?>()) {
      return (data != null ? _ihhublgx.DataExport.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iets3626.LiftRightException?>()) {
      return (data != null ? _iets3626.LiftRightException.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ik2vgyss.LiftSession?>()) {
      return (data != null ? _ik2vgyss.LiftSession.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iurai6k7.RepRecord?>()) {
      return (data != null ? _iurai6k7.RepRecord.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i5vkjsor.SensorPair?>()) {
      return (data != null ? _i5vkjsor.SensorPair.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ix6ekk0g.ShareGrant?>()) {
      return (data != null ? _ix6ekk0g.ShareGrant.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iigd95ic.Team?>()) {
      return (data != null ? _iigd95ic.Team.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ifi02tl5.TeamAggregate?>()) {
      return (data != null ? _ifi02tl5.TeamAggregate.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ieh36xwc.TeamProfile?>()) {
      return (data != null ? _ieh36xwc.TeamProfile.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iy88a0nt.UserSettings?>()) {
      return (data != null ? _iy88a0nt.UserSettings.fromJson(data) : null) as T;
    }
    if (t == List<double>) {
      return (data as List).map((e) => deserialize<double>(e)).toList() as T;
    }
    if (t == List<_ik2vgyss.LiftSession>) {
      return (data as List)
              .map((e) => deserialize<_ik2vgyss.LiftSession>(e))
              .toList()
          as T;
    }
    if (t == List<_ikb30yzz.CalibrationProfile>) {
      return (data as List)
              .map((e) => deserialize<_ikb30yzz.CalibrationProfile>(e))
              .toList()
          as T;
    }
    if (t == List<_ix6ekk0g.ShareGrant>) {
      return (data as List)
              .map((e) => deserialize<_ix6ekk0g.ShareGrant>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_iurai6k7.RepRecord>) {
      return (data as List)
              .map((e) => deserialize<_iurai6k7.RepRecord>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_iurai6k7.RepRecord>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_iurai6k7.RepRecord>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_ixvababj.LiftSession>) {
      return (data as List)
              .map((e) => deserialize<_ixvababj.LiftSession>(e))
              .toList()
          as T;
    }
    if (t == List<_izwxegp0.ShareGrant>) {
      return (data as List)
              .map((e) => deserialize<_izwxegp0.ShareGrant>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _ikb30yzz.CalibrationProfile => 'CalibrationProfile',
      _iz86k848.CreatedWithCode => 'CreatedWithCode',
      _ihhublgx.DataExport => 'DataExport',
      _iets3626.LiftRightException => 'LiftRightException',
      _ik2vgyss.LiftSession => 'LiftSession',
      _iurai6k7.RepRecord => 'RepRecord',
      _i5vkjsor.SensorPair => 'SensorPair',
      _ix6ekk0g.ShareGrant => 'ShareGrant',
      _iigd95ic.Team => 'Team',
      _ifi02tl5.TeamAggregate => 'TeamAggregate',
      _ieh36xwc.TeamProfile => 'TeamProfile',
      _iy88a0nt.UserSettings => 'UserSettings',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('liftright.', '');
    }

    switch (data) {
      case _ikb30yzz.CalibrationProfile():
        return 'CalibrationProfile';
      case _iz86k848.CreatedWithCode():
        return 'CreatedWithCode';
      case _ihhublgx.DataExport():
        return 'DataExport';
      case _iets3626.LiftRightException():
        return 'LiftRightException';
      case _ik2vgyss.LiftSession():
        return 'LiftSession';
      case _iurai6k7.RepRecord():
        return 'RepRecord';
      case _i5vkjsor.SensorPair():
        return 'SensorPair';
      case _ix6ekk0g.ShareGrant():
        return 'ShareGrant';
      case _iigd95ic.Team():
        return 'Team';
      case _ifi02tl5.TeamAggregate():
        return 'TeamAggregate';
      case _ieh36xwc.TeamProfile():
        return 'TeamProfile';
      case _iy88a0nt.UserSettings():
        return 'UserSettings';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'CalibrationProfile') {
      return deserialize<_ikb30yzz.CalibrationProfile>(data['data']);
    }
    if (dataClassName == 'CreatedWithCode') {
      return deserialize<_iz86k848.CreatedWithCode>(data['data']);
    }
    if (dataClassName == 'DataExport') {
      return deserialize<_ihhublgx.DataExport>(data['data']);
    }
    if (dataClassName == 'LiftRightException') {
      return deserialize<_iets3626.LiftRightException>(data['data']);
    }
    if (dataClassName == 'LiftSession') {
      return deserialize<_ik2vgyss.LiftSession>(data['data']);
    }
    if (dataClassName == 'RepRecord') {
      return deserialize<_iurai6k7.RepRecord>(data['data']);
    }
    if (dataClassName == 'SensorPair') {
      return deserialize<_i5vkjsor.SensorPair>(data['data']);
    }
    if (dataClassName == 'ShareGrant') {
      return deserialize<_ix6ekk0g.ShareGrant>(data['data']);
    }
    if (dataClassName == 'Team') {
      return deserialize<_iigd95ic.Team>(data['data']);
    }
    if (dataClassName == 'TeamAggregate') {
      return deserialize<_ifi02tl5.TeamAggregate>(data['data']);
    }
    if (dataClassName == 'TeamProfile') {
      return deserialize<_ieh36xwc.TeamProfile>(data['data']);
    }
    if (dataClassName == 'UserSettings') {
      return deserialize<_iy88a0nt.UserSettings>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('liftright', this);
    _iacc.Protocol().registerHostProtocol('liftright', this);
  }

  @override
  String getModuleName() => 'liftright';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
