import 'package:flutter_test/flutter_test.dart';
import 'package:liftright/services/cue_service.dart';
import 'package:liftright/pose/simulated_pose_source.dart';
import 'package:liftright/services/local_store.dart';
import 'package:liftright/services/sync_service.dart';
import 'package:liftright/state/app_state.dart';
import 'package:liftright_client/liftright_client.dart' as api;
import 'package:liftright_core/liftright_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

final testCal = synthCalibration(CameraSetup.side);

SessionSummary makeSummary({DateTime? start, int reps = 3}) {
  final sc = LiftScript([
    for (var i = 0; i < reps; i++) i.isEven ? LiftSpec.squat : LiftSpec.stoop,
  ]);
  final p = PosePipeline(cal: testCal);
  final out = <RepEvent>[];
  for (final f in PoseSynth(script: sc).generate()) {
    final fr = p.push(f);
    if (fr.rep != null) out.add(fr.rep!);
  }
  final s0 = start ?? DateTime.now().subtract(const Duration(minutes: 5));
  return SessionSummary.fromPipeline(
    p,
    id: const Uuid().v4(),
    startedAt: s0,
    endedAt: s0.add(const Duration(minutes: 1)),
    mode: SessionMode.feedback,
    reps: out,
  );
}

/// Counts cues without touching speech/audio plugins.
class FakeCues extends CueService {
  final sent = <Channel>[];
  @override
  Future<void> cue(Channel c) async {
    cuesSent++;
    sent.add(c);
  }

  @override
  Future<void> say(String text) async {}
}

AppState testApp(LocalStore store, {CueService? cues}) => AppState(
  store,
  cues: cues ?? FakeCues(),
  cameraFactory: ({bool frontCamera = false}) => null,
);

void main() {
  late LocalStore store;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = await LocalStore.open();
  });

  test('toServer maps every field and carries no video or keypoints', () {
    final s = makeSummary();
    final m = toServer(s);
    expect(m.clientId.toString(), s.id);
    expect(m.repCount, s.repCount);
    expect(m.reps, hasLength(s.repCount));
    expect(m.flexionThreshold, 45);
    expect(m.view, 'side');
    expect(
      m.reps!.first.peakLateral,
      isNull,
      reason: 'side view cannot see side bend',
    );
    expect(m.reps!.first.peakKneeFlexion, isNotNull);
    expect(m.alertsStoop, s.alertCounts['stoop']);
    expect(m.repsWithin, s.reps.where((r) => r.withinThresholds).length);
    expect(
      m.reps!.where((r) => r.flags.contains('flexion')).length,
      s.flagged(Channel.flexion),
    );
    expect(m.toJson().toString(), isNot(contains('leftShoulder')));
  });

  test(
    'sync uploads queued sessions once and survives failures with backoff',
    () async {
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
    },
  );

  test('sync does nothing while signed out', () async {
    var calls = 0;
    final sync = SyncService(
      store: store,
      uploadSession: (_) async => calls++,
      uploadCalibration: (_) async {},
      isSignedIn: () => false,
    );
    await store.addSession(makeSummary());
    expect(await sync.syncNow(), 0);
    expect(calls, 0);
  });

  test(
    'calibration is uploaded before the first session that uses it',
    () async {
      final order = <String>[];
      final sync = SyncService(
        store: store,
        uploadSession: (_) async => order.add('session'),
        uploadCalibration: (c) async => order.add('cal:${c.clientId}'),
        isSignedIn: () => true,
      );
      const calId = '11111111-1111-4111-8111-111111111111';
      await store.saveCalibration(testCal.withId(calId, DateTime.now()));
      final s = makeSummary();
      await store.addSession(
        SessionSummary.fromJson({...s.toJson(), 'calibrationId': calId}),
      );
      await store.addSession(
        SessionSummary.fromJson({
          ...makeSummary().toJson(),
          'calibrationId': calId,
        }),
      );
      await sync.syncNow();
      expect(order, ['cal:$calId', 'session', 'session']);
    },
  );

  test('local retention purges old sessions (B-06 mirror)', () async {
    await store.setRetentionDays(30);
    await store.addSession(
      makeSummary(start: DateTime.now().subtract(const Duration(days: 40))),
    );
    await store.addSession(makeSummary());
    expect(await store.purgeOld(), 1);
    expect(store.sessions, hasLength(1));
    expect(store.queue, hasLength(1));
  });

  test(
    'settings persist and clamp; team profile applies only when accepted',
    () async {
      final app = testApp(store);
      await app.updateThresholds(flexion: 5, speed: 120, stoopEnabled: false);
      expect(app.config.flexionThresholdDeg, 20);
      final reloaded = testApp(store);
      expect(reloaded.config.stoopEnabled, isFalse);
      expect(reloaded.config.speedThresholdDps, 120);
      expect(reloaded.acceptedTeamProfileVersion, 0);
      await reloaded.acceptTeamProfile(2, flexion: 25);
      expect(reloaded.config.flexionThresholdDeg, 25);
      expect(testApp(store).acceptedTeamProfileVersion, 2);
    },
  );

  test('wipe deletes everything on the device', () async {
    await store.addSession(makeSummary());
    await store.setOnboardingDone();
    await store.wipe();
    expect(store.sessions, isEmpty);
    expect(store.queue, isEmpty);
    expect(store.onboardingDone, isFalse);
  });

  test(
    'session controller cues alerts in feedback mode but not in quiet mode',
    () async {
      for (final mode in SessionMode.values) {
        SharedPreferences.setMockInitialValues({});
        final cues = FakeCues();
        final app = testApp(await LocalStore.open(), cues: cues);
        await app.setMode(mode);
        await app.saveCalibration(testCal);
        final c = SessionController(app);
        final sc = LiftScript([LiftSpec.stoop, LiftSpec.stoop]);
        for (final f in PoseSynth(script: sc).generate()) {
          c.onFrame(f);
        }
        expect(c.reps, hasLength(2));
        if (mode == SessionMode.feedback) {
          expect(cues.sent, containsAll([Channel.stoop, Channel.flexion]));
        } else {
          expect(cues.cuesSent, 0);
        }
      }
    },
  );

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

  test('cue phrases never use verdict words (G10)', () {
    for (final p in CueService.phrases.values) {
      expect(
        p,
        isNot(
          matches(RegExp('safe|good|correct|wrong|bad', caseSensitive: false)),
        ),
      );
    }
    expect(CueService.phrases.keys.toSet(), Channel.values.toSet());
  });

  test('switching camera source clears the calibration', () async {
    final app = AppState(
      store,
      cues: FakeCues(),
      cameraFactory: ({bool frontCamera = false}) =>
          SimulatedPoseSourceForTest(),
    );
    expect(app.usingDemo, isFalse);
    await app.saveCalibration(testCal);
    await app.useSource(demo: true);
    expect(app.usingDemo, isTrue);
    expect(app.calibration, isNull);
  });

  test(
    'demo source keeps frame time monotonic across scenario changes',
    () async {
      final src = SimulatedPoseSource();
      final times = <double>[];
      final sub = src.frames.listen((f) => times.add(f.tMs));
      await src.start();
      await Future<void>.delayed(const Duration(milliseconds: 250));
      src.setScenario(SimScenario.stoop);
      await Future<void>.delayed(const Duration(milliseconds: 250));
      await src.stop();
      await sub.cancel();
      expect(times.length, greaterThan(10));
      for (var i = 1; i < times.length; i++) {
        expect(times[i], greaterThan(times[i - 1]));
      }
    },
  );

  test('without a camera the app falls back to the demo lifter', () {
    final app = testApp(store);
    expect(app.cameraAvailable, isFalse);
    expect(app.usingDemo, isTrue);
  });
}

/// A non-simulated stand-in for the camera source.
class SimulatedPoseSourceForTest extends SimulatedPoseSource {
  @override
  bool get isSimulated => false;
}
