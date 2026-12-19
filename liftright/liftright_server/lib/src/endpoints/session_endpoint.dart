import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../util/guard.dart';

/// Session summaries (B-02, B-03). Every query is scoped to the caller.
class LiftSessionEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static final uploadLimiter = RateLimiter(120, const Duration(minutes: 1));
  static const _flags = {'flexion', 'twist', 'lateral', 'speed', 'stoop'};
  static const _views = {'side', 'front'};

  /// Idempotent upload keyed by [LiftSession.clientId]. Re-uploading the same
  /// clientId returns the stored row unchanged. A clientId owned by another
  /// user is rejected without revealing its contents.
  Future<LiftSession> upload(Session session, LiftSession s) async {
    final owner = ownerOf(session);
    uploadLimiter.check(owner);
    _validate(s);

    final existing = await LiftSession.db.findFirstRow(session,
        where: (t) => t.clientId.equals(s.clientId),
        include: LiftSession.include(reps: RepRecord.includeList()));
    if (existing != null) {
      if (existing.ownerId != owner) {
        throw fail('conflict', 'Session id already in use');
      }
      return existing;
    }

    return session.db.transaction((tx) async {
      final row = await LiftSession.db.insertRow(
          session,
          s.copyWith(
            id: null,
            ownerId: owner,
            uploadedAt: DateTime.now().toUtc(),
            repCount: s.reps?.length ?? s.repCount,
            repsWithin: s.reps == null
                ? s.repsWithin
                : s.reps!.where((r) => r.flags.isEmpty).length,
            reps: null,
          ),
          transaction: tx);
      final reps = await RepRecord.db.insert(
          session,
          [
            for (final r in s.reps ?? const <RepRecord>[])
              r.copyWith(id: null, liftSessionId: row.id!, liftSession: null)
          ],
          transaction: tx);
      return row.copyWith(reps: reps);
    });
  }

  Future<List<LiftSession>> list(Session session,
      {int? limit, int? offset}) async {
    final owner = ownerOf(session);
    return LiftSession.db.find(session,
        where: (t) => t.ownerId.equals(owner),
        orderByList: (t) => [t.startedAt.desc()],
        limit: (limit ?? 50).clamp(1, 200),
        offset: (offset ?? 0).clamp(0, 1 << 30));
  }

  Future<LiftSession?> get(Session session, UuidValue clientId) async {
    final owner = ownerOf(session);
    return LiftSession.db.findFirstRow(session,
        where: (t) => t.clientId.equals(clientId) & t.ownerId.equals(owner),
        include: LiftSession.include(
            reps: RepRecord.includeList(orderBy: (r) => r.idx)));
  }

  Future<bool> delete(Session session, UuidValue clientId) async {
    final owner = ownerOf(session);
    final rows = await LiftSession.db.deleteWhere(session,
        where: (t) => t.clientId.equals(clientId) & t.ownerId.equals(owner));
    return rows.isNotEmpty;
  }

  void _validate(LiftSession s) {
    if (!s.endedAt.isAfter(s.startedAt) && s.endedAt != s.startedAt) {
      throw fail('invalid', 'endedAt before startedAt');
    }
    if (s.endedAt.difference(s.startedAt) > const Duration(hours: 16)) {
      throw fail('invalid', 'session longer than 16 h');
    }
    if (s.mode != 'feedback' && s.mode != 'quiet') {
      throw fail('invalid', 'mode must be feedback or quiet');
    }
    checkRange('flexionThreshold', s.flexionThreshold, 15, 60);
    checkRange('twistThreshold', s.twistThreshold, 10, 30);
    checkRange('lateralThreshold', s.lateralThreshold, 5, 20);
    checkRange('speedThreshold', s.speedThreshold, 30, 240);
    for (final (n, v) in [
      ('exposureNeutralSec', s.exposureNeutralSec),
      ('exposureModerateSec', s.exposureModerateSec),
      ('exposureAwkwardSec', s.exposureAwkwardSec),
    ]) {
      checkRange(n, v, 0, 16 * 3600);
    }
    for (final (n, v) in [
      ('alertsFlexion', s.alertsFlexion),
      ('alertsTwist', s.alertsTwist),
      ('alertsLateral', s.alertsLateral),
      ('alertsSpeed', s.alertsSpeed),
      ('alertsStoop', s.alertsStoop),
    ]) {
      checkRange(n, v, 0, 100000);
    }
    if (!_views.contains(s.view)) throw fail('invalid', 'unknown camera view');
    if (s.dataQualityFlags.length > 20) throw fail('invalid', 'too many flags');
    final reps = s.reps ?? const [];
    if (reps.length > 20000) throw fail('invalid', 'too many reps');
    for (final r in reps) {
      checkRange('rep.peakFlexion', r.peakFlexion, -180, 180);
      checkRange('rep.peakTwist', r.peakTwist, 0, 180);
      if (r.peakLateral != null) checkRange('rep.peakLateral', r.peakLateral!, 0, 180);
      checkRange('rep.peakSpeed', r.peakSpeed, 0, 2000);
      if (r.peakKneeFlexion != null) checkRange('rep.peakKneeFlexion', r.peakKneeFlexion!, -10, 180);
      checkRange('rep.durationMs', r.durationMs, 0, 600000);
      if (!r.flags.every(_flags.contains)) throw fail('invalid', 'unknown rep flag');
    }
  }
}
