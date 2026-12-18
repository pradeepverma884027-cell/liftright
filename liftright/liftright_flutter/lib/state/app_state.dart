import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liftright_core/liftright_core.dart';
import 'package:uuid/uuid.dart';

import '../sensors/ble_source.dart';
import '../sensors/sensor_source.dart';
import '../sensors/simulated_source.dart';
import '../services/background_service.dart';
import '../services/feedback_service.dart';
import '../services/local_store.dart';
import '../services/sync_service.dart';

/// App-wide state: settings, calibration, sensor source, history, sync.
class AppState extends ChangeNotifier {
  final LocalStore store;
  final FeedbackService feedback;
  SyncService? sync;
  late SensorSource source;
  bool useSimulator;

  PipelineConfig config = const PipelineConfig();
  SessionMode mode = SessionMode.feedback;
  int acceptedTeamProfileVersion = 0;

  AppState(this.store, {FeedbackService? feedback, this.useSimulator = true})
      : feedback = feedback ?? FeedbackService() {
    source = useSimulator ? SimulatedSource() : BleSource();
    _loadSettings();
  }

  // ---------------- settings (S-01..S-03) ----------------
  void _loadSettings() {
    final s = store.settings;
    num? n(String k) => s[k] as num?;
    config = const PipelineConfig().withThresholds(
      flexion: n('flexion')?.toDouble(),
      twist: n('twist')?.toDouble(),
      lateral: n('lateral')?.toDouble(),
      speed: n('speed')?.toDouble(),
      flexionEnabled: s['flexionOn'] as bool?,
      asymmetryEnabled: s['asymOn'] as bool?,
      speedEnabled: s['speedOn'] as bool?,
    );
    mode = SessionMode.values.byName((s['mode'] as String?) ?? 'feedback');
    feedback.mode = FeedbackMode.values.byName((s['feedback'] as String?) ?? 'haptic');
    feedback.intensity = (s['intensity'] as int?) ?? 200;
    acceptedTeamProfileVersion = (s['teamProfileVersion'] as int?) ?? 0;
  }

  Future<void> _saveSettings() => store.saveSettings({
        'flexion': config.flexionThresholdDeg,
        'twist': config.twistThresholdDeg,
        'lateral': config.lateralThresholdDeg,
        'speed': config.speedThresholdDps,
        'flexionOn': config.flexionEnabled,
        'asymOn': config.asymmetryEnabled,
        'speedOn': config.speedEnabled,
        'mode': mode.name,
        'feedback': feedback.mode.name,
        'intensity': feedback.intensity,
        'teamProfileVersion': acceptedTeamProfileVersion,
      });

  Future<void> updateThresholds({
    double? flexion,
    double? twist,
    double? lateral,
    double? speed,
    bool? flexionEnabled,
    bool? asymmetryEnabled,
    bool? speedEnabled,
  }) async {
    config = config.withThresholds(
      flexion: flexion,
      twist: twist,
      lateral: lateral,
      speed: speed,
      flexionEnabled: flexionEnabled,
      asymmetryEnabled: asymmetryEnabled,
      speedEnabled: speedEnabled,
    );
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setMode(SessionMode m) async {
    mode = m;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setFeedback(FeedbackMode m, {int? intensity}) async {
    feedback.mode = m;
    if (intensity != null) feedback.intensity = intensity.clamp(1, 255);
    await _saveSettings();
    notifyListeners();
  }

  /// B-07: a published team profile applies only after the worker accepts.
  Future<void> acceptTeamProfile(int version,
      {double? flexion, double? twist, double? lateral, double? speed}) async {
    acceptedTeamProfileVersion = version;
    await updateThresholds(flexion: flexion, twist: twist, lateral: lateral, speed: speed);
  }

  // ---------------- sensors ----------------
  Future<void> switchSource({required bool simulator}) async {
    if (simulator == useSimulator) return;
    await source.disconnect();
    useSimulator = simulator;
    source = simulator ? SimulatedSource() : BleSource();
    notifyListeners();
  }

  // ---------------- calibration (F-02) ----------------
  ({String id, PairCalibration cal, DateTime at})? get calibration => store.calibration;

  Future<void> saveCalibration(PairCalibration c) async {
    await store.saveCalibration(const Uuid().v4(), c, DateTime.now());
    notifyListeners();
  }

  // ---------------- history ----------------
  List<SessionSummary> get sessions => store.sessions;

  Future<void> addSession(SessionSummary s) async {
    await store.addSession(s);
    notifyListeners();
    unawaited(syncNow());
  }

  Future<void> deleteSession(String id) async {
    await store.deleteSession(id);
    notifyListeners();
  }

  Future<void> setRetentionDays(int days) async {
    await store.setRetentionDays(days);
    await store.purgeOld();
    notifyListeners();
  }

  Future<void> wipeLocal() async {
    await store.wipe();
    _loadSettings();
    notifyListeners();
  }

  Future<int> syncNow() async {
    final n = await (sync?.syncNow() ?? Future.value(0));
    notifyListeners();
    return n;
  }
}

/// Live session runner: pipeline + feedback + summary (F-03..F-05, R-01).
class SessionController extends ChangeNotifier {
  final AppState app;
  late final LiftPipeline pipeline;
  final reps = <RepEvent>[];
  final String id = const Uuid().v4();
  late final DateTime startedAt;
  StreamSubscription<SamplePair>? _sub;
  Frame? last;
  final history = <Frame>[]; // last ~8 s for the scope view
  int _sinceNotify = 0;
  bool running = false;
  Channel? lastCue;
  DateTime? lastCueAt;

  SessionController(this.app) {
    final cal = app.calibration;
    pipeline = LiftPipeline(cfg: app.config, cal: cal?.cal ?? PairCalibration.identity);
  }

  Future<void> start() async {
    startedAt = DateTime.now();
    running = true;
    await BackgroundService.start();
    final src = app.source;
    if (src is SimulatedSource &&
        (src.scenario == SimScenario.stand || src.scenario == SimScenario.calibrationBend)) {
      src.setScenario(SimScenario.mixed);
    }
    _sub = src.samples.listen(onSample);
    await src.startStreaming();
    notifyListeners();
  }

  void onSample(SamplePair p) {
    final f = pipeline.push(p.$1, p.$2);
    last = f;
    history.add(f);
    if (history.length > 800) history.removeRange(0, history.length - 800);
    if (f.rep != null) reps.add(f.rep!);
    if (f.alerts.isNotEmpty && app.mode == SessionMode.feedback) {
      lastCue = f.alerts.first;
      lastCueAt = DateTime.now();
      unawaited(app.feedback.cue(f.alerts.first));
    }
    // UI at ~20 Hz; a rep or an alert repaints immediately.
    if (++_sinceNotify >= 5 || f.rep != null || f.alerts.isNotEmpty) {
      _sinceNotify = 0;
      notifyListeners();
    }
  }

  Future<SessionSummary> stop() async {
    running = false;
    await _sub?.cancel();
    await app.source.stopStreaming();
    await BackgroundService.stop();
    final s = SessionSummary.fromPipeline(
      pipeline,
      id: id,
      calibrationId: app.calibration?.id,
      startedAt: startedAt,
      endedAt: DateTime.now(),
      mode: app.mode,
      reps: List.of(reps),
    );
    await app.addSession(s);
    notifyListeners();
    return s;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

/// Makes [AppState] available to the widget tree.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
