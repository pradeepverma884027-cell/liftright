// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftright/main.dart';
import 'package:liftright/pose/simulated_pose_source.dart';
import 'package:liftright/screens/setup_screen.dart';
import 'package:liftright/services/cue_service.dart';
import 'package:liftright/services/local_store.dart';
import 'package:liftright_core/liftright_core.dart';
import 'package:liftright/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> freshApp({bool onboarded = false}) async {
  SharedPreferences.setMockInitialValues(
    onboarded ? {'onboarding.v1': true} : {},
  );
  return AppState(
    await LocalStore.open(),
    cues: FakeCues(),
    cameraFactory: ({bool frontCamera = false}) => null,
  );
}

class FakeCues extends CueService {
  @override
  Future<void> cue(Channel c) async => cuesSent++;
  @override
  Future<void> say(String text) async {}
}

/// Camera setup: tap calibrate, wait out the countdown and 3 s capture.
Future<void> calibrate(WidgetTester t) async {
  await t.tap(find.text('Set up camera'));
  await t.pumpAndSettle();
  await pumpFor(t, const Duration(milliseconds: 300));
  final btn = find.byKey(const Key('setup.calibrate'));
  await t.ensureVisible(btn);
  await t.tap(btn);
  for (
    var i = 0;
    i < 14 && find.byKey(const Key('setup.done')).evaluate().isEmpty;
    i++
  ) {
    await pumpFor(t, const Duration(milliseconds: 500));
  }
}

void tallView(WidgetTester t) {
  t.view.physicalSize = const Size(480, 2200);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

Future<void> pumpFor(WidgetTester t, Duration d) async {
  // Wall clock (simulator sample timing) and fake clock (its Timer) both advance.
  await t.runAsync(() => Future<void>.delayed(d));
  await t.pump(d);
}

void main() {
  testWidgets('onboarding requires acknowledging the limits', (t) async {
    tallView(t);
    final app = await freshApp();
    await t.pumpWidget(LiftRightApp(app: app, backendAvailable: false));
    expect(find.text('LiftRight'), findsOneWidget);
    expect(find.textContaining('does not diagnose'), findsOneWidget);
    final btn = find.byKey(const Key('onboarding.continue'));
    await t.ensureVisible(btn);
    expect(t.widget<FilledButton>(btn).onPressed, isNull);
    await t.tap(find.byType(Checkbox));
    await t.pump();
    await t.tap(btn);
    await t.pumpAndSettle();
    expect(find.text('START SESSION'), findsOneWidget);
  });

  testWidgets('copy rule: no screen says "safe lift" or "good lift"', (
    t,
  ) async {
    tallView(t);
    final app = await freshApp(onboarded: true);
    await t.pumpWidget(LiftRightApp(app: app, backendAvailable: false));
    await t.pumpAndSettle();
    expect(
      find.textContaining(
        RegExp('safe lift|good lift|correct form', caseSensitive: false),
      ),
      findsNothing,
    );
  });

  testWidgets(
    'full flow with the demo camera: setup -> calibrate -> live -> summary',
    (t) async {
      tallView(t);
      SetupScreen.countdownSeconds = 1;
      final app = await freshApp(onboarded: true);
      await t.pumpWidget(LiftRightApp(app: app, backendAvailable: false));
      await t.pumpAndSettle();

      final start = find.byKey(const Key('home.start'));
      expect(
        t.widget<FilledButton>(start).onPressed,
        isNull,
        reason: 'needs calibration',
      );
      expect(find.textContaining('Demo lifter'), findsOneWidget);

      await calibrate(t);
      expect(find.textContaining('Calibration OK · side view'), findsOneWidget);
      expect(app.calibration?.view, CameraView.side);
      await t.ensureVisible(find.byKey(const Key('setup.done')));
      await t.tap(find.byKey(const Key('setup.done')));
      await t.pumpAndSettle();

      // Live session: the mixed demo produces reps (and cues) within ~12 s.
      expect(t.widget<FilledButton>(start).onPressed, isNotNull);
      await t.tap(start);
      await t.pump();
      for (var i = 0; i < 26; i++) {
        await pumpFor(t, const Duration(milliseconds: 500));
      }
      expect(find.text('FORWARD BEND'), findsOneWidget);
      expect(
        find.textContaining('KNEE BEND'),
        findsOneWidget,
        reason: 'side view shows knees',
      );
      expect(
        find.text('SIDE BEND'),
        findsNothing,
        reason: 'side view cannot see side bend',
      );
      expect(
        app.cues.cuesSent,
        greaterThan(0),
        reason: 'the stoop in the mix cues',
      );
      await t.ensureVisible(find.byKey(const Key('live.stop')));
      await t.tap(find.byKey(const Key('live.stop')));
      for (
        var i = 0;
        i < 6 && find.text('Session summary').evaluate().isEmpty;
        i++
      ) {
        await pumpFor(t, const Duration(milliseconds: 300));
      }

      expect(find.text('Session summary'), findsOneWidget);
      expect(app.sessions, hasLength(1));
      final s = app.sessions.single;
      expect(s.repCount, greaterThanOrEqualTo(2));
      expect(s.view, CameraView.side);
      expect(s.calibrationId, app.calibration!.id);
      expect(
        app.store.queue,
        contains(s.id),
        reason: 'queued for sync (offline-first)',
      );
      expect(find.textContaining('not a safety rating'), findsOneWidget);
    },
  );

  testWidgets('front-view calibration switches the live channels', (t) async {
    tallView(t);
    SetupScreen.countdownSeconds = 1;
    final app = await freshApp(onboarded: true);
    (app.source as SimulatedPoseSource).setView(CameraSetup.front);
    await t.pumpWidget(LiftRightApp(app: app, backendAvailable: false));
    await t.pumpAndSettle();
    await calibrate(t);
    expect(app.calibration?.view, CameraView.front);
    await t.tap(find.byKey(const Key('setup.done')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('home.start')));
    await t.pump();
    await pumpFor(t, const Duration(milliseconds: 600));
    expect(find.text('SIDE BEND'), findsOneWidget);
    expect(find.textContaining('KNEE BEND'), findsNothing);
    await t.ensureVisible(find.byKey(const Key('live.stop')));
    await t.tap(find.byKey(const Key('live.stop')));
    for (
      var i = 0;
      i < 6 && find.text('Session summary').evaluate().isEmpty;
      i++
    ) {
      await pumpFor(t, const Duration(milliseconds: 300));
    }
    expect(find.text('Session summary'), findsOneWidget);
  });
}
