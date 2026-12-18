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
import 'package:liftright_server/src/generated/lift_session.dart' as _imghybw1;
import 'package:liftright_server/src/generated/share_grant.dart' as _ikywhor6;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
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

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_ikb30yzz.CalibrationProfile>,
          _is.getType<_iz86k848.CreatedWithCode>,
          _is.getType<_ihhublgx.DataExport>,
          _is.getType<_iets3626.LiftRightException>,
          _is.getType<_ik2vgyss.LiftSession>,
          _is.getType<_iurai6k7.RepRecord>,
          _is.getType<_i5vkjsor.SensorPair>,
          _is.getType<_ix6ekk0g.ShareGrant>,
          _is.getType<_iigd95ic.Team>,
          _is.getType<_ifi02tl5.TeamAggregate>,
          _is.getType<_ieh36xwc.TeamProfile>,
          _is.getType<_iy88a0nt.UserSettings>,
          _is.getType<_ikb30yzz.CalibrationProfile?>,
          _is.getType<_iz86k848.CreatedWithCode?>,
          _is.getType<_ihhublgx.DataExport?>,
          _is.getType<_iets3626.LiftRightException?>,
          _is.getType<_ik2vgyss.LiftSession?>,
          _is.getType<_iurai6k7.RepRecord?>,
          _is.getType<_i5vkjsor.SensorPair?>,
          _is.getType<_ix6ekk0g.ShareGrant?>,
          _is.getType<_iigd95ic.Team?>,
          _is.getType<_ifi02tl5.TeamAggregate?>,
          _is.getType<_ieh36xwc.TeamProfile?>,
          _is.getType<_iy88a0nt.UserSettings?>,
          _is.getType<List<double>>,
          _is.getType<List<_ik2vgyss.LiftSession>>,
          _is.getType<List<_ikb30yzz.CalibrationProfile>>,
          _is.getType<List<_ix6ekk0g.ShareGrant>>,
          _is.getType<List<String>>,
          _is.getType<List<_iurai6k7.RepRecord>>,
          _is.getType<List<_iurai6k7.RepRecord>?>,
          _is.getType<List<_imghybw1.LiftSession>>,
          _is.getType<List<_ikywhor6.ShareGrant>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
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

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'calibration_profile',
      dartName: 'CalibrationProfile',
      schema: 'public',
      module: 'liftright',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'clientId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'ownerId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'sensorPairId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'thoraxBias',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<double>',
        ),
        _isp.ColumnDefinition(
          name: 'pelvisBias',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<double>',
        ),
        _isp.ColumnDefinition(
          name: 'thoraxMount',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<double>',
        ),
        _isp.ColumnDefinition(
          name: 'pelvisMount',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<double>',
        ),
        _isp.ColumnDefinition(
          name: 'thoraxGyroNoiseDps',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'pelvisGyroNoiseDps',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'headingResolved',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'calibration_client_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'clientId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'calibration_owner_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'ownerId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'lift_session',
      dartName: 'LiftSession',
      schema: 'public',
      module: 'liftright',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'clientId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'ownerId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'calibrationClientId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'startedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'endedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'mode',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'flexionThreshold',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'twistThreshold',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'lateralThreshold',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'speedThreshold',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'exposureNeutralSec',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'exposureModerateSec',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'exposureAwkwardSec',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'alertsFlexion',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'alertsTwist',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'alertsLateral',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'alertsSpeed',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'dataQualityFlags',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<String>',
        ),
        _isp.ColumnDefinition(
          name: 'repCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'repsWithin',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'uploadedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'lift_session_client_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'clientId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'lift_session_owner_started_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'ownerId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'startedAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'rep_record',
      dartName: 'RepRecord',
      schema: 'public',
      module: 'liftright',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'liftSessionId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'idx',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'startMs',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'durationMs',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'peakInclination',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'peakFlexion',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'peakTwist',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'peakLateral',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'peakSpeed',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'peakJerk',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'flags',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<String>',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'rep_record_fk_0',
          columns: ['liftSessionId'],
          referenceTable: 'lift_session',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'sensor_pair',
      dartName: 'SensorPair',
      schema: 'public',
      module: 'liftright',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'ownerId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'thoraxId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'pelvisId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'firmware',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'sensor_pair_owner_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'ownerId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'share_grant',
      dartName: 'ShareGrant',
      schema: 'public',
      module: 'liftright',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'ownerId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'codeHash',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'granteeId',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'scope',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'expiresAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'revokedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'share_grant_owner_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'ownerId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'share_grant_grantee_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'granteeId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'share_grant_code_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'codeHash',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'team',
      dartName: 'Team',
      schema: 'public',
      module: 'liftright',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'adminId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'joinCodeHash',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'profileFlexion',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'profileTwist',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'profileLateral',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'profileSpeed',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'profileVersion',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'team_join_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'joinCodeHash',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'user_settings',
      dartName: 'UserSettings',
      schema: 'public',
      module: 'liftright',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'ownerId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'consentAggregates',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'consentResearch',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'consentVersion',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'consentAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'retentionDays',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '90',
        ),
        _isp.ColumnDefinition(
          name: 'teamId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'user_settings_owner_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'ownerId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _is.getType<_ikb30yzz.CalibrationProfile?>()) {
      return (data != null ? _ikb30yzz.CalibrationProfile.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iz86k848.CreatedWithCode?>()) {
      return (data != null ? _iz86k848.CreatedWithCode.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ihhublgx.DataExport?>()) {
      return (data != null ? _ihhublgx.DataExport.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iets3626.LiftRightException?>()) {
      return (data != null ? _iets3626.LiftRightException.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ik2vgyss.LiftSession?>()) {
      return (data != null ? _ik2vgyss.LiftSession.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iurai6k7.RepRecord?>()) {
      return (data != null ? _iurai6k7.RepRecord.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i5vkjsor.SensorPair?>()) {
      return (data != null ? _i5vkjsor.SensorPair.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ix6ekk0g.ShareGrant?>()) {
      return (data != null ? _ix6ekk0g.ShareGrant.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iigd95ic.Team?>()) {
      return (data != null ? _iigd95ic.Team.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ifi02tl5.TeamAggregate?>()) {
      return (data != null ? _ifi02tl5.TeamAggregate.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ieh36xwc.TeamProfile?>()) {
      return (data != null ? _ieh36xwc.TeamProfile.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iy88a0nt.UserSettings?>()) {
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
    if (t == _is.getType<List<_iurai6k7.RepRecord>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_iurai6k7.RepRecord>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_imghybw1.LiftSession>) {
      return (data as List)
              .map((e) => deserialize<_imghybw1.LiftSession>(e))
              .toList()
          as T;
    }
    if (t == List<_ikywhor6.ShareGrant>) {
      return (data as List)
              .map((e) => deserialize<_ikywhor6.ShareGrant>(e))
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
      } on _is.DeserializationTypeNotFoundException catch (_) {}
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
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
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
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('liftright', this);
    _iacs.Protocol().registerHostProtocol('liftright', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _ikb30yzz.CalibrationProfile:
        return _ikb30yzz.CalibrationProfile.t;
      case _ik2vgyss.LiftSession:
        return _ik2vgyss.LiftSession.t;
      case _iurai6k7.RepRecord:
        return _iurai6k7.RepRecord.t;
      case _i5vkjsor.SensorPair:
        return _i5vkjsor.SensorPair.t;
      case _ix6ekk0g.ShareGrant:
        return _ix6ekk0g.ShareGrant.t;
      case _iigd95ic.Team:
        return _iigd95ic.Team.t;
      case _iy88a0nt.UserSettings:
        return _iy88a0nt.UserSettings.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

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
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
