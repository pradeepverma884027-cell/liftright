import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Deletes sessions older than each user's retention window and expired
/// share grants (B-06). Returns the number of sessions deleted.
Future<int> purgeExpired(Session session, {DateTime? now}) async {
  final t0 = (now ?? DateTime.now()).toUtc();
  var deleted = 0;

  // Users with explicit settings.
  final settings = await UserSettings.db.find(session);
  final explicit = <String>{};
  for (final s in settings) {
    explicit.add(s.ownerId);
    final cutoff = t0.subtract(Duration(days: s.retentionDays));
    final rows = await LiftSession.db.deleteWhere(session,
        where: (t) => t.ownerId.equals(s.ownerId) & (t.startedAt < cutoff));
    deleted += rows.length;
  }
  // Everyone else gets the 90-day default.
  final defaultCutoff = t0.subtract(const Duration(days: 90));
  final rows = await LiftSession.db.deleteWhere(session,
      where: (t) =>
          (t.startedAt < defaultCutoff) &
          (explicit.isEmpty ? Constant.bool(true) : t.ownerId.notInSet(explicit)));
  deleted += rows.length;

  // Grants expired more than 30 days ago are removed entirely.
  await ShareGrant.db.deleteWhere(session,
      where: (t) => t.expiresAt < t0.subtract(const Duration(days: 30)));
  return deleted;
}

/// Account deletion cascade (S-04). Team rows the user administers are
/// deleted too; members are detached.
Future<int> deleteAllFor(Session session, String owner) async {
  return session.db.transaction((tx) async {
    var n = 0;
    n += (await LiftSession.db.deleteWhere(session,
            where: (t) => t.ownerId.equals(owner), transaction: tx))
        .length;
    n += (await CalibrationProfile.db.deleteWhere(session,
            where: (t) => t.ownerId.equals(owner), transaction: tx))
        .length;
    n += (await SensorPair.db.deleteWhere(session,
            where: (t) => t.ownerId.equals(owner), transaction: tx))
        .length;
    n += (await ShareGrant.db.deleteWhere(session,
            where: (t) => t.ownerId.equals(owner) | t.granteeId.equals(owner),
            transaction: tx))
        .length;
    final teams = await Team.db.deleteWhere(session,
        where: (t) => t.adminId.equals(owner), transaction: tx);
    for (final team in teams) {
      final members = await UserSettings.db.find(session,
          where: (t) => t.teamId.equals(team.id), transaction: tx);
      for (final m in members) {
        await UserSettings.db
            .updateRow(session, m.copyWith(teamId: null), transaction: tx);
      }
    }
    n += teams.length;
    n += (await UserSettings.db.deleteWhere(session,
            where: (t) => t.ownerId.equals(owner), transaction: tx))
        .length;
    return n;
  });
}
