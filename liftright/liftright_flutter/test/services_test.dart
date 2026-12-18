import 'package:flutter_test/flutter_test.dart';
import 'package:liftright/services/feedback_service.dart';
import 'package:liftright/services/local_store.dart';
import 'package:liftright/services/sync_service.dart';
import 'package:liftright/state/app_state.dart';
import 'package:liftright_client/liftright_client.dart' as api;
import 'package:liftright_core/liftright_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

SessionSummary makeSummary({DateTime? start, int reps = 3}) {
  final sc = LiftScript([for (var i = 0; i < reps; i++) i.isEven ? LiftSpec.hinge : LiftSpec.stoop]);
  final p = LiftPipeline();
  final out = <RepEvent>[];
  for (final d in SynthGenerator(sc.at).generate(sc.total + 1)) {
    final f = p.push(d.thorax, d.pelvis);
    if (f.rep != null) out.add(f.rep!);
  }
  final s0 = start ?? DateTime.now().subtract(const Duration(minutes: 5));
  return SessionSummary.fromPipeline(p,
      id: const Uuid().v4(), startedAt: s0, endedAt: s0.add(const Duration(minutes: 1)),
      mode: SessionMode.feedback, reps: out);
}

void main() {
  late LocalStore store;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = await LocalStore.open();
  });

  test('toServer maps every field and carries no raw data', () {
    final s = makeSummary();
    final m = toServer(s);
    expect(m.clientId.toString(), s.id);
    expect(m.repCount, s.repCount);
    expect(m.reps, hasLength(s.repCount));
    expect(m.flexionThreshold, 30);
    expect(m.repsWithin, s.reps.where((r) => r.withinThresholds).length);
    expect(m.reps!.where((r) => r.flags.contains('flexion')).length, s.flagged(Channel.flexion));
    expect(m.toJson().keys, isNot(contains('samples')));
  });

  test('sync uploads queued sessions once and survives failures with backoff', () async {
    final uploaded = <String>[];
    var fail = true;
    final sync = SyncService(
      store: store,
      uploadSession: (s) async {
        if (fail) throw Exception('offline');
        uploaded.add(s.clientId.toString());
      },
      uploadCalibration: (_) async {},
      isSignedIn: () => true,
    );
    final a = makeSummary(), b = makeSummary();
    await store.addSession(a);
    await store.addSession(b);
    expect(store.queue, [a.id, b.id]);

    expect(await sync.syncNow(), 0);
    expect(sync.lastError, contains('offline'));
    expect(sync.nextDelay, const Duration(seconds: 5));
    expect(store.queue, hasLength(2), reason: 'nothing lost on failure');

    fail = false;
    expect(await sync.syncNow(), 2);
    expect(uploaded, [a.id, b.id]);
    expect(store.queue, isEmpty);
    expect(await sync.syncNow(), 0, reason: 'nothing re-uploaded');
    sync.dispose();
  });

  test('sync does nothing while signed out', () async {
    var calls = 0;
    final sync = SyncService(
        store: store,
        uploadSession: (_) async => calls++,
        uploadCalibration: (_) async {},
        isSignedIn: () => false);
    await store.addSession(makeSummary());
    expect(await sync.syncNow(), 0);
    expect(calls, 0);
  });

  test('calibration is uploaded before the first session that uses it', () async {
    final order = <String>[];
    final sync = SyncService(
        store: store,
        uploadSession: (_) async => order.add('session'),
        uploadCalibration: (c) async => order.add('cal:${c.clientId}'),
        isSignedIn: () => true);
    const calId = '11111111-1111-4111-8111-111111111111';
    await store.saveCalibration(calId, PairCalibration.identity, DateTime.now());
    final s = makeSummary();
    await store.addSession(SessionSummary.fromJson({...s.toJson(), 'calibrationId': calId}));
    await store.addSession(SessionSummary.fromJson({...makeSummary().toJson(), 'calibrationId': calId}));
    await sync.syncNow();
    expect(order, ['cal:$calId', 'session', 'session']);
  });

  test('local retention purges old sessions (B-06 mirror)', () async {
    await store.setRetentionDays(30);
    await store.addSession(makeSummary(start: DateTime.now().subtract(const Duration(days: 40))));
    await store.addSession(makeSummary());
    expect(await store.purgeOld(), 1);
    expect(store.sessions, hasLength(1));
    expect(store.queue, hasLength(1));
  });

  test('settings persist and clamp; team profile applies only when accepted', () async {
    final app = AppState(store, feedback: FeedbackService());
    await app.updateThresholds(flexion: 5, speed: 120);
    expect(app.config.flexionThresholdDeg, 15);
    final reloaded = AppState(store);
    expect(reloaded.config.speedThresholdDps, 120);
    expect(reloaded.acceptedTeamProfileVersion, 0);
    await reloaded.acceptTeamProfile(2, flexion: 25);
    expect(reloaded.config.flexionThresholdDeg, 25);
    expect(AppState(store).acceptedTeamProfileVersion, 2);
  });

  test('wipe deletes everything on the device', () async {
    await store.addSession(makeSummary());
    await store.setOnboardingDone();
    await store.wipe();
    expect(store.sessions, isEmpty);
    expect(store.queue, isEmpty);
    expect(store.onboardingDone, isFalse);
  });

  test('session controller cues alerts in feedback mode but not in quiet mode', () async {
    for (final mode in SessionMode.values) {
      SharedPreferences.setMockInitialValues({});
      final app = AppState(await LocalStore.open());
      await app.setMode(mode);
      final c = SessionController(app);
      final sc = LiftScript([LiftSpec.stoop, LiftSpec.stoop.copyRest(3)]);
      for (final d in SynthGenerator(sc.at).generate(sc.total)) {
        c.onSample((d.thorax, d.pelvis));
      }
      expect(c.reps, hasLength(2));
      expect(app.feedback.cuesSent, mode == SessionMode.feedback ? greaterThan(0) : 0);
    }
  });

  test('json export contains sessions and settings', () async {
    await store.addSession(makeSummary());
    final j = store.exportJson();
    expect(j, contains('"sessions"'));
    expect(j, contains('"retentionDays"'));
  });

  test('server model JSON round trip via generated protocol', () {
    final m = toServer(makeSummary());
    final back = api.LiftSession.fromJson(m.toJson());
    expect(back.repCount, m.repCount);
  });
}

extension on LiftSpec {
  LiftSpec copyRest(double r) => LiftSpec(
      thoraxPeak: thoraxPeak, pelvisPeak: pelvisPeak, twistPeak: twistPeak, lateralPeak: lateralPeak,
      descendS: descendS, holdS: holdS, ascendS: ascendS, restS: r);
}
