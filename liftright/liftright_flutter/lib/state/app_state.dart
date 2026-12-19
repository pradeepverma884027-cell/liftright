import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liftright_core/liftright_core.dart';
import 'package:uuid/uuid.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../pose/camera_support.dart';
import '../pose/pose_source.dart';
import '../pose/simulated_pose_source.dart';
import '../services/cue_service.dart';
import '../services/local_store.dart';
import '../services/sync_service.dart';

/// App-wide state: settings, calibration, pose source, history, sync.
class AppState extends ChangeNotifier {
  final LocalStore store;
  final CueService cues;
  SyncService? sync;
  late PoseSource source;

  PipelineConfig config = const PipelineConfig();
  SessionMode mode = SessionMode.feedback;
  int acceptedTeamProfileVersion = 0;
  bool frontCamera = false;

  /// Builds the camera source; injectable so tests and web use the demo.
  final PoseSource? Function({bool frontCamera}) cameraFactory;

  AppState(
    this.store, {
    CueService? cues,
    PoseSource? Function({bool frontCamera})? cameraFactory,
  }) : cues = cues ?? CueService(),
       cameraFactory = cameraFactory ?? createCameraPoseSource {
    _loadSettings();
    source = _makeSource(
      useDemo: (store.settings['demo'] as bool?) ?? !cameraAvailable,
    );
  }

  bool get cameraAvailable => cameraFactory(frontCamera: frontCamera) != null;
  bool get usingDemo => source.isSimulated;

  PoseSource _makeSource({required bool useDemo}) =>
      (useDemo ? null : cameraFactory(frontCamera: frontCamera)) ??
      SimulatedPoseSource();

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
      stoopEnabled: s['stoopOn'] as bool?,
    );
    mode = SessionMode.values.byName((s['mode'] as String?) ?? 'feedback');
    cues.mode = CueMode.values.byName((s['cue'] as String?) ?? 'voice');
    acceptedTeamProfileVersion = (s['teamProfileVersion'] as int?) ?? 0;
    frontCamera = (s['frontCamera'] as bool?) ?? false;
  }

  Future<void> _saveSettings() => store.saveSettings({
    'flexion': config.flexionThresholdDeg,
    'twist': config.twistThresholdDeg,
    'lateral': config.lateralThresholdDeg,
    'speed': config.speedThresholdDps,
    'flexionOn': config.flexionEnabled,
    'asymOn': config.asymmetryEnabled,
    'speedOn': config.speedEnabled,
    'stoopOn': config.stoopEnabled,
    'mode': mode.name,
    'cue': cues.mode.name,
    'teamProfileVersion': acceptedTeamProfileVersion,
    'frontCamera': frontCamera,
    'demo': usingDemo,
  });

  Future<void> updateThresholds({
    double? flexion,
    double? twist,
    double? lateral,
    double? speed,
    bool? flexionEnabled,
    bool? asymmetryEnabled,
    bool? speedEnabled,
    bool? stoopEnabled,
  }) async {
    config = config.withThresholds(
      flexion: flexion,
      twist: twist,
      lateral: lateral,
      speed: speed,
      flexionEnabled: flexionEnabled,
      asymmetryEnabled: asymmetryEnabled,
      speedEnabled: speedEnabled,
      stoopEnabled: stoopEnabled,
    );
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setMode(SessionMode m) async {
    mode = m;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setCueMode(CueMode m) async {
    cues.mode = m;
    await _saveSettings();
    notifyListeners();
  }

  /// B-07: a published team profile applies only after the worker accepts.
  Future<void> acceptTeamProfile(
    int version, {
    double? flexion,
    double? twist,
    double? lateral,
    double? speed,
  }) async {
    acceptedTeamProfileVersion = version;
    await updateThresholds(
      flexion: flexion,
      twist: twist,
      lateral: lateral,
      speed: speed,
    );
  }

  // ---------------- source ----------------
  /// Switch between the phone camera and the demo lifter. A new camera
  /// placement needs a new calibration, so the old one is cleared.
  Future<void> useSource({required bool demo, bool? front}) async {
    if (demo == usingDemo && (front == null || front == frontCamera)) return;
    await source.dispose();
    if (front != null) frontCamera = front;
    source = _makeSource(useDemo: demo);
    await store.clearCalibration();
    await _saveSettings();
    notifyListeners();
  }

  // ---------------- calibration (F-02) ----------------
  PoseCalibration? get calibration => store.calibration;

  Future<PoseCalibration> saveCalibration(PoseCalibration c) async {
    final withId = c.withId(const Uuid().v4(), DateTime.now());
    await store.saveCalibration(withId);
    notifyListeners();
    return withId;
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

/// Live session runner: pipeline + cues + summary (F-03..F-05, R-01).
class SessionController extends ChangeNotifier {
  final AppState app;
  late final PosePipeline pipeline;
  final reps = <RepEvent>[];
  final String id = const Uuid().v4();
  late final DateTime startedAt;
  StreamSubscription<PoseFrame>? _sub;
  Frame? last;
  PoseFrame? lastPose;
  final history = <Frame>[]; // last ~8 s for the scope view
  bool running = false;
  Channel? lastCue;
  DateTime? lastCueAt;

  SessionController(this.app) {
    final cal = app.calibration;
    if (cal == null) throw StateError('calibrate first');
    pipeline = PosePipeline(cfg: app.config, cal: cal);
  }

  Future<void> start() async {
    startedAt = DateTime.now();
    running = true;
    try {
      await WakelockPlus.enable(); // the screen must stay on while filming
    } catch (_) {}
    final src = app.source;
    if (src is SimulatedPoseSource && src.scenario == SimScenario.stand) {
      src.setScenario(SimScenario.mixed);
    }
    _sub = src.frames.listen(onFrame);
    await src.start();
    notifyListeners();
  }

  void onFrame(PoseFrame p) {
    final f = pipeline.push(p);
    last = f;
    lastPose = p;
    history.add(f);
    if (history.length > 240) history.removeRange(0, history.length - 240);
    if (f.rep != null) reps.add(f.rep!);
    if (f.alerts.isNotEmpty && app.mode == SessionMode.feedback) {
      lastCue = f.alerts.first;
      lastCueAt = DateTime.now();
      unawaited(app.cues.cue(f.alerts.first));
    }
    notifyListeners(); // camera rate (~30 fps) is a fine UI rate
  }

  Future<SessionSummary> stop() async {
    running = false;
    await _sub?.cancel();
    await app.source.stop();
    try {
      await WakelockPlus.disable();
    } catch (_) {}
    final s = SessionSummary.fromPipeline(
      pipeline,
      id: id,
      calibrationId: pipeline.cal.id,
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
