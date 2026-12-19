import 'package:liftright_server/src/generated/protocol.dart';
import 'package:liftright_server/src/endpoints/session_endpoint.dart';
import 'package:liftright_server/src/endpoints/share_endpoint.dart';
import 'package:liftright_server/src/endpoints/team_endpoint.dart';
import 'package:liftright_server/src/util/retention.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

TestSessionBuilder as(TestSessionBuilder b, String user) => b.copyWith(
    authentication: AuthenticationOverride.authenticationInfo(user, {}));

RepRecord rep(int i, {List<String> flags = const []}) => RepRecord(
      liftSessionId: 0,
      idx: i,
      startMs: i * 4000,
      durationMs: 2400,
      peakFlexion: flags.contains('flexion') ? 50 : 22,
      peakTwist: 4,
      peakLateral: 3,
      peakSpeed: 70,
      peakKneeFlexion: 60,
      flags: flags,
    );

LiftSession summary({UuidValue? id, DateTime? start, List<RepRecord>? reps}) {
  final s = start ?? DateTime.now().toUtc().subtract(const Duration(hours: 1));
  return LiftSession(
    clientId: id ?? const Uuid().v4obj(),
    ownerId: 'ignored-server-sets-this',
    startedAt: s,
    endedAt: s.add(const Duration(minutes: 30)),
    mode: 'feedback',
    view: 'side',
    flexionThreshold: 45,
    twistThreshold: 20,
    lateralThreshold: 12,
    speedThreshold: 90,
    exposureNeutralSec: 1500,
    exposureModerateSec: 250,
    exposureAwkwardSec: 50,
    alertsFlexion: 1,
    alertsTwist: 0,
    alertsLateral: 0,
    alertsSpeed: 0,
    alertsStoop: 0,
    dataQualityFlags: [],
    repCount: 0,
    repsWithin: 0,
    uploadedAt: DateTime.now().toUtc(),
    reps: reps ?? [rep(1), rep(2, flags: ['flexion'])],
  );
}

Matcher throwsCode(String code) =>
    throwsA(isA<LiftRightException>().having((e) => e.code, 'code', code));

void main() {
  setUp(() {
    LiftSessionEndpoint.uploadLimiter.reset();
    ShareEndpoint.redeemLimiter.reset();
    TeamEndpoint.joinLimiter.reset();
  });

  withServerpod('LiftRight backend', (sb, endpoints) {
    final alice = as(sb, 'alice'), bob = as(sb, 'bob'), anon = sb;

    group('auth (B-01/B-03)', () {
      test('unauthenticated calls are rejected', () async {
        await expectLater(endpoints.liftSession.list(anon),
            throwsA(isA<ServerpodUnauthenticatedException>()));
      });
    });

    group('session upload (B-02)', () {
      test('upload stores summary, server sets owner and counts', () async {
        final s = await endpoints.liftSession.upload(alice, summary());
        expect(s.ownerId, 'alice');
        expect(s.repCount, 2);
        expect(s.repsWithin, 1);
        expect(s.reps, hasLength(2));
      });

      test('upload is idempotent on clientId', () async {
        final id = const Uuid().v4obj();
        final a = await endpoints.liftSession.upload(alice, summary(id: id));
        final b = await endpoints.liftSession.upload(alice, summary(id: id));
        expect(b.id, a.id);
        expect(await endpoints.liftSession.list(alice), hasLength(1));
      });

      test('reusing another user\'s clientId is rejected without leaking', () async {
        final id = const Uuid().v4obj();
        await endpoints.liftSession.upload(alice, summary(id: id));
        await expectLater(
            endpoints.liftSession.upload(bob, summary(id: id)), throwsCode('conflict'));
      });

      test('bounds validation rejects bad values', () async {
        await expectLater(
            endpoints.liftSession.upload(alice, summary().copyWith(flexionThreshold: 5)),
            throwsCode('invalid'));
        await expectLater(
            endpoints.liftSession.upload(alice, summary(reps: [rep(1, flags: ['hack'])])),
            throwsCode('invalid'));
        await expectLater(
            endpoints.liftSession.upload(alice, summary().copyWith(mode: 'x')),
            throwsCode('invalid'));
      });

      test('rate limit trips after 120 uploads/min', () async {
        for (var i = 0; i < 120; i++) {
          LiftSessionEndpoint.uploadLimiter.check('carol');
        }
        expect(() => LiftSessionEndpoint.uploadLimiter.check('carol'),
            throwsA(isA<LiftRightException>()));
      });
    });

    group('cross-tenant isolation (IDOR, T2)', () {
      test('bob cannot list, get or delete alice\'s sessions', () async {
        final s = await endpoints.liftSession.upload(alice, summary());
        expect(await endpoints.liftSession.list(bob), isEmpty);
        expect(await endpoints.liftSession.get(bob, s.clientId), isNull);
        expect(await endpoints.liftSession.delete(bob, s.clientId), isFalse);
        expect(await endpoints.liftSession.get(alice, s.clientId), isNotNull);
      });
    });

    group('sharing (B-04)', () {
      test('grant -> redeem -> read -> revoke', () async {
        await endpoints.liftSession.upload(alice, summary());
        final g = await endpoints.share.create(alice, scope: 'summary', days: 7);
        expect(g.code, matches(RegExp(r'^[A-Z2-9]{4}-[A-Z2-9]{4}-[A-Z2-9]{4}$')));

        await expectLater(endpoints.share.sessionsFor(bob, g.id), throwsCode('forbidden'));
        await endpoints.share.redeem(bob, g.code.toLowerCase());
        final shared = await endpoints.share.sessionsFor(bob, g.id);
        expect(shared, hasLength(1));
        expect(shared.single.reps, isNull, reason: 'summary scope strips reps');

        await endpoints.share.revoke(alice, g.id);
        await expectLater(endpoints.share.sessionsFor(bob, g.id), throwsCode('forbidden'));
      });

      test('code is single-holder and only the owner can revoke', () async {
        final g = await endpoints.share.create(alice, scope: 'sessions');
        await endpoints.share.redeem(bob, g.code);
        await expectLater(
            endpoints.share.redeem(as(sb, 'mallory'), g.code), throwsCode('not_found'));
        await expectLater(endpoints.share.revoke(bob, g.id), throwsCode('not_found'));
        await expectLater(endpoints.share.redeem(alice, g.code), throwsCode('not_found'));
      });

      test('plaintext code is never stored', () async {
        final g = await endpoints.share.create(alice, scope: 'summary');
        final mine = await endpoints.share.myGrants(alice);
        expect(mine.single.codeHash, isNot(contains(g.code)));
      });
    });

    group('team aggregates (B-05) and profiles (B-07)', () {
      test('admin gets nothing until 5 consenting members have data', () async {
        final team = await endpoints.team.create(alice, 'Dock 4');
        for (var i = 0; i < 5; i++) {
          final w = as(sb, 'worker$i');
          await endpoints.team.join(w, team.code);
          await endpoints.liftSession.upload(w, summary());
          if (i < 4) await endpoints.account.setConsent(w, aggregates: true, research: false);
        }
        final before = await endpoints.team.aggregate(alice, team.id);
        expect(before.available, isFalse);
        expect(before.cohortSize, 0, reason: 'small cohorts are not disclosed');
        expect(before.repCount, isNull);

        await endpoints.account
            .setConsent(as(sb, 'worker4'), aggregates: true, research: false);
        final after = await endpoints.team.aggregate(alice, team.id);
        expect(after.available, isTrue);
        expect(after.cohortSize, 5);
        expect(after.repCount, 10);
        expect(after.percentWithin, 50);
        expect(after.flexionFlagRate, 0.5);
      });

      test('non-admins cannot read aggregates or publish profiles', () async {
        final team = await endpoints.team.create(alice, 'Dock 5');
        await endpoints.team.join(bob, team.code);
        await expectLater(endpoints.team.aggregate(bob, team.id), throwsCode('forbidden'));
        await expectLater(
            endpoints.team.publishProfile(bob, team.id, flexion: 25), throwsCode('forbidden'));
      });

      test('published profile is visible to members, version bumps', () async {
        final team = await endpoints.team.create(alice, 'Dock 6');
        await endpoints.team.join(bob, team.code);
        await endpoints.team.publishProfile(alice, team.id, flexion: 25, speed: 80);
        final p = await endpoints.team.myTeamProfile(bob);
        expect(p!.version, 1);
        expect(p.flexion, 25);
        await expectLater(endpoints.team.publishProfile(alice, team.id, flexion: 5),
            throwsCode('invalid'));
      });
    });

    group('privacy controls (S-04, B-06)', () {
      test('retention purges sessions older than the user window', () async {
        await endpoints.account.setRetentionDays(alice, 30);
        await endpoints.liftSession.upload(alice,
            summary(start: DateTime.now().toUtc().subtract(const Duration(days: 40))));
        await endpoints.liftSession.upload(alice, summary());
        await endpoints.liftSession.upload(bob,
            summary(start: DateTime.now().toUtc().subtract(const Duration(days: 60))));
        final n = await purgeExpired(sb.build());
        expect(n, 1);
        expect(await endpoints.liftSession.list(alice), hasLength(1));
        expect(await endpoints.liftSession.list(bob), hasLength(1),
            reason: 'default 90 days');
      });

      test('export returns everything; delete-all removes it', () async {
        await endpoints.liftSession.upload(alice, summary());
        await endpoints.share.create(alice, scope: 'summary');
        final ex = await endpoints.account.exportAll(alice);
        expect(ex.sessions, hasLength(1));
        expect(ex.grants, hasLength(1));
        expect(ex.sessions.single.reps, hasLength(2));

        final n = await endpoints.account.deleteAllMyData(alice);
        expect(n, greaterThanOrEqualTo(3));
        expect(await endpoints.liftSession.list(alice), isEmpty);
        expect(await endpoints.share.myGrants(alice), isEmpty);
      });

      test('consent is version-stamped', () async {
        final s = await endpoints.account.setConsent(alice, aggregates: true, research: false);
        expect(s.consentVersion, isNotNull);
        expect(s.consentAt, isNotNull);
      });

      test('calibration upload is owner-scoped, idempotent and validated', () async {
        CalibrationProfile cal({UuidValue? id, String view = 'side', double like = 0.9}) =>
            CalibrationProfile(
              clientId: id ?? const Uuid().v4obj(),
              ownerId: '',
              view: view,
              facing: 1,
              uprightDeg: 2.5,
              shoulderTorsoRatio: 0.2,
              hipTorsoRatio: 0.1,
              twistOffsetDeg: 1,
              meanLikelihood: like,
              createdAt: DateTime.now().toUtc(),
            );
        final id = const Uuid().v4obj();
        final c = await endpoints.account.uploadCalibration(alice, cal(id: id));
        expect(c.ownerId, 'alice');
        expect((await endpoints.account.uploadCalibration(alice, cal(id: id))).id, c.id);
        await expectLater(
            endpoints.account.uploadCalibration(bob, cal(id: id)), throwsCode('conflict'));
        await expectLater(
            endpoints.account.uploadCalibration(alice, cal(view: 'angled')), throwsCode('invalid'));
        await expectLater(
            endpoints.account.uploadCalibration(alice, cal(like: 2)), throwsCode('invalid'));
      });

      test('session validation: camera view and stoop flag', () async {
        final ok = await endpoints.liftSession.upload(
            alice, summary(reps: [rep(1, flags: ['stoop'])]));
        expect(ok.reps!.single.flags, ['stoop']);
        await expectLater(
            endpoints.liftSession.upload(alice, summary().copyWith(view: 'top')),
            throwsCode('invalid'));
        await expectLater(
            endpoints.liftSession.upload(alice, summary(reps: [rep(1, flags: ['jerk'])])),
            throwsCode('invalid'));
      });
    });
  });
}
