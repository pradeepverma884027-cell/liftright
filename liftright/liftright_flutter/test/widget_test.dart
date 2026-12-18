// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftright/main.dart';
import 'package:liftright/services/local_store.dart';
import 'package:liftright/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> freshApp({bool onboarded = false}) async {
  SharedPreferences.setMockInitialValues(onboarded ? {'onboarding.v1': true} : {});
  return AppState(await LocalStore.open());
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

  testWidgets('copy rule: no screen says "safe lift" or "good lift"', (t) async {
    tallView(t);
    final app = await freshApp(onboarded: true);
    await t.pumpWidget(LiftRightApp(app: app, backendAvailable: false));
    await t.pumpAndSettle();
    expect(find.textContaining(RegExp('safe lift|good lift|correct form', caseSensitive: false)), findsNothing);
  });

  testWidgets('full flow with the simulator: pair -> calibrate -> live -> summary', (t) async {
    tallView(t);
    final app = await freshApp(onboarded: true);
    await t.pumpWidget(LiftRightApp(app: app, backendAvailable: false));
    await t.pumpAndSettle();

    final start = find.byKey(const Key('home.start'));
    expect(t.widget<FilledButton>(start).onPressed, isNull, reason: 'needs pairing + calibration');

    // Pair
    await t.tap(find.text('Pair sensors'));
    await t.pumpAndSettle();
    await pumpFor(t, const Duration(milliseconds: 400));
    expect(find.text('LiftRight SIM A'), findsOneWidget);
    await t.tap(find.text('Upper').first);
    await t.pump();
    await t.tap(find.text('Lower').last);
    await t.pump();
    await t.tap(find.byKey(const Key('pair.connect')));
    await pumpFor(t, const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    for (final cb in find.byType(Checkbox).evaluate().toList()) {
      await t.tap(find.byWidget(cb.widget));
      await t.pump();
    }
    await t.tap(find.byKey(const Key('pair.done')));
    await t.pumpAndSettle();

    // Calibrate (3 s still + 2.5 s bend of simulated data in real time)
    await t.tap(find.text('Calibrate'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('cal.start')));
    for (var i = 0; i < 14 && find.byKey(const Key('cal.done')).evaluate().isEmpty; i++) {
      await pumpFor(t, const Duration(milliseconds: 500));
    }
    expect(find.text('Calibration OK'), findsOneWidget);
    expect(app.calibration, isNotNull);
    await t.tap(find.byKey(const Key('cal.done')));
    await t.pumpAndSettle();

    // Live session: the mixed scenario produces reps within ~10 s.
    expect(t.widget<FilledButton>(start).onPressed, isNotNull);
    await t.tap(start);
    await t.pump();
    for (var i = 0; i < 24; i++) {
      await pumpFor(t, const Duration(milliseconds: 500));
    }
    expect(find.text('CH1 FLEXION'), findsOneWidget);
    await t.ensureVisible(find.byKey(const Key('live.stop')));
    await t.tap(find.byKey(const Key('live.stop')));
    for (var i = 0; i < 6 && find.text('Session summary').evaluate().isEmpty; i++) {
      await pumpFor(t, const Duration(milliseconds: 300));
    }

    // Summary
    expect(find.text('Session summary'), findsOneWidget);
    expect(app.sessions, hasLength(1));
    final s = app.sessions.single;
    expect(s.repCount, greaterThanOrEqualTo(2));
    expect(s.calibrationId, app.calibration!.id);
    expect(app.store.queue, contains(s.id), reason: 'queued for sync (offline-first)');
    expect(find.textContaining('not a safety rating'), findsOneWidget);
  });
}
