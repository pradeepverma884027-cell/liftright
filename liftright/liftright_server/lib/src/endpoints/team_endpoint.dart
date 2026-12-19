import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../util/guard.dart';
import 'account_endpoint.dart';

/// Teams and k-anonymous aggregates (B-05) and threshold profiles (B-07).
/// The admin never receives per-person rows.
class TeamEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Minimum consenting members with data before any aggregate is returned.
  static const minCohort = 5;
  static final joinLimiter = RateLimiter(10, const Duration(minutes: 10));

  Future<CreatedWithCode> create(Session session, String name) async {
    final owner = ownerOf(session);
    final n = name.trim();
    if (n.isEmpty || n.length > 80) throw fail('invalid', 'name 1-80 chars');
    final code = newCode();
    final team = await Team.db.insertRow(
        session,
        Team(
            name: n,
            adminId: owner,
            joinCodeHash: hashCode256(code),
            createdAt: DateTime.now().toUtc()));
    return CreatedWithCode(id: team.id!, code: code);
  }

  Future<TeamProfile> join(Session session, String code) async {
    final me = ownerOf(session);
    joinLimiter.check(me);
    final team = await Team.db
        .findFirstRow(session, where: (t) => t.joinCodeHash.equals(hashCode256(code)));
    if (team == null) throw fail('not_found', 'Invalid team code');
    final s = await AccountEndpoint.settingsFor(session, me);
    await UserSettings.db.updateRow(session, s.copyWith(teamId: team.id));
    return _profile(team);
  }

  Future<void> leave(Session session) async {
    final s = await AccountEndpoint.settingsFor(session, ownerOf(session));
    await UserSettings.db.updateRow(session, s.copyWith(teamId: null));
  }

  Future<TeamProfile?> myTeamProfile(Session session) async {
    final s = await AccountEndpoint.settingsFor(session, ownerOf(session));
    if (s.teamId == null) return null;
    final team = await Team.db.findById(session, s.teamId!);
    return team == null ? null : _profile(team);
  }

  /// Admin publishes recommended thresholds. Workers see them and must accept
  /// in the app; nothing changes on a device automatically.
  Future<TeamProfile> publishProfile(Session session, int teamId,
      {double? flexion, double? twist, double? lateral, double? speed}) async {
    final team = await _adminTeam(session, teamId);
    if (flexion != null) checkRange('flexion', flexion, 20, 75);
    if (twist != null) checkRange('twist', twist, 10, 40);
    if (lateral != null) checkRange('lateral', lateral, 5, 25);
    if (speed != null) checkRange('speed', speed, 30, 240);
    final updated = await Team.db.updateRow(
        session,
        team.copyWith(
          profileFlexion: flexion,
          profileTwist: twist,
          profileLateral: lateral,
          profileSpeed: speed,
          profileVersion: team.profileVersion + 1,
        ));
    return _profile(updated);
  }

  Future<TeamAggregate> aggregate(Session session, int teamId,
      {int? windowDays}) async {
    windowDays ??= 28;
    await _adminTeam(session, teamId);
    checkRange('windowDays', windowDays, 1, 365);
    final since = DateTime.now().toUtc().subtract(Duration(days: windowDays));
    final members = await UserSettings.db.find(session,
        where: (t) => t.teamId.equals(teamId) & t.consentAggregates.equals(true));
    final ids = members.map((m) => m.ownerId).toSet();
    final sessions = ids.isEmpty
        ? <LiftSession>[]
        : await LiftSession.db.find(session,
            where: (t) => t.ownerId.inSet(ids) & (t.startedAt > since),
            include: LiftSession.include(reps: RepRecord.includeList()));
    final cohort = sessions.map((s) => s.ownerId).toSet().length;
    if (cohort < minCohort) {
      return TeamAggregate(
        teamId: teamId,
        windowDays: windowDays,
        available: false,
        reason: 'Fewer than $minCohort consenting members with data',
        cohortSize: cohort < minCohort ? 0 : cohort, // do not leak exact small counts
      );
    }
    var reps = 0, within = 0, fFlex = 0, fTwist = 0, fLat = 0, fSpeed = 0, fStoop = 0;
    var neutral = 0.0, moderate = 0.0, awkward = 0.0;
    for (final s in sessions) {
      neutral += s.exposureNeutralSec;
      moderate += s.exposureModerateSec;
      awkward += s.exposureAwkwardSec;
      for (final r in s.reps ?? const <RepRecord>[]) {
        reps++;
        if (r.flags.isEmpty) within++;
        if (r.flags.contains('flexion')) fFlex++;
        if (r.flags.contains('twist')) fTwist++;
        if (r.flags.contains('lateral')) fLat++;
        if (r.flags.contains('speed')) fSpeed++;
        if (r.flags.contains('stoop')) fStoop++;
      }
    }
    final total = neutral + moderate + awkward;
    double rate(int n) => reps == 0 ? 0 : n / reps;
    return TeamAggregate(
      teamId: teamId,
      windowDays: windowDays,
      available: true,
      cohortSize: cohort,
      sessionCount: sessions.length,
      repCount: reps,
      percentWithin: reps == 0 ? 100 : 100 * within / reps,
      flexionFlagRate: rate(fFlex),
      twistFlagRate: rate(fTwist),
      lateralFlagRate: rate(fLat),
      speedFlagRate: rate(fSpeed),
      stoopFlagRate: rate(fStoop),
      awkwardShare: total == 0 ? 0 : awkward / total,
      moderateShare: total == 0 ? 0 : moderate / total,
    );
  }

  Future<Team> _adminTeam(Session session, int teamId) async {
    final team = await Team.db.findById(session, teamId);
    if (team == null || team.adminId != ownerOf(session)) {
      throw fail('forbidden', 'Team admin only');
    }
    return team;
  }

  TeamProfile _profile(Team t) => TeamProfile(
        teamId: t.id!,
        name: t.name,
        version: t.profileVersion,
        flexion: t.profileFlexion,
        twist: t.profileTwist,
        lateral: t.profileLateral,
        speed: t.profileSpeed,
      );
}
