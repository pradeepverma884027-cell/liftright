import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../util/guard.dart';
import '../util/retention.dart';

/// Consent, retention, export, delete-all, sensors and calibrations (S-04, B-06).
class AccountEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static const currentConsentVersion = '2026-12-v1';

  Future<UserSettings> settings(Session session) async =>
      settingsFor(session, ownerOf(session));

  static Future<UserSettings> settingsFor(Session session, String owner) async {
    final s = await UserSettings.db
        .findFirstRow(session, where: (t) => t.ownerId.equals(owner));
    return s ??
        await UserSettings.db.insertRow(session, UserSettings(ownerId: owner));
  }

  /// Opt in/out of team aggregates and research. Consent is version-stamped.
  Future<UserSettings> setConsent(Session session,
      {required bool aggregates, required bool research}) async {
    final s = await settings(session);
    return UserSettings.db.updateRow(
        session,
        s.copyWith(
          consentAggregates: aggregates,
          consentResearch: research,
          consentVersion: currentConsentVersion,
          consentAt: DateTime.now().toUtc(),
        ));
  }

  Future<UserSettings> setRetentionDays(Session session, int days) async {
    checkRange('retentionDays', days, 7, 3650);
    final s = await settings(session);
    return UserSettings.db.updateRow(session, s.copyWith(retentionDays: days));
  }

  Future<DataExport> exportAll(Session session) async {
    final owner = ownerOf(session);
    return DataExport(
      settings: await settings(session),
      sessions: await LiftSession.db.find(session,
          where: (t) => t.ownerId.equals(owner),
          orderBy: (t) => t.startedAt,
          include: LiftSession.include(reps: RepRecord.includeList())),
      calibrations: await CalibrationProfile.db
          .find(session, where: (t) => t.ownerId.equals(owner)),
      grants: await ShareGrant.db.find(session, where: (t) => t.ownerId.equals(owner)),
    );
  }

  /// Deletes every row this user owns, immediately. Returns rows deleted.
  Future<int> deleteAllMyData(Session session) async =>
      deleteAllFor(session, ownerOf(session));

  /// Idempotent on clientId, like session upload.
  Future<CalibrationProfile> uploadCalibration(
      Session session, CalibrationProfile c) async {
    final owner = ownerOf(session);
    if (c.view != 'side' && c.view != 'front') throw fail('invalid', 'unknown camera view');
    if (c.facing != 1 && c.facing != -1) throw fail('invalid', 'facing must be 1 or -1');
    checkRange('uprightDeg', c.uprightDeg, -45, 45);
    checkRange('shoulderTorsoRatio', c.shoulderTorsoRatio, 0, 3);
    checkRange('hipTorsoRatio', c.hipTorsoRatio, 0, 3);
    checkRange('twistOffsetDeg', c.twistOffsetDeg, -180, 180);
    checkRange('meanLikelihood', c.meanLikelihood, 0, 1);
    final existing = await CalibrationProfile.db
        .findFirstRow(session, where: (t) => t.clientId.equals(c.clientId));
    if (existing != null) {
      if (existing.ownerId != owner) throw fail('conflict', 'Calibration id already in use');
      return existing;
    }
    return CalibrationProfile.db
        .insertRow(session, c.copyWith(id: null, ownerId: owner));
  }
}
