import 'dart:async';
import 'dart:math' as math;

import 'package:liftright_client/liftright_client.dart' as api;
import 'package:liftright_core/liftright_core.dart';

import 'local_store.dart';

/// Converts a core [SessionSummary] to the server model. No video or keypoints.
api.LiftSession toServer(SessionSummary s) {
  final t = s.thresholds;
  double th(String k) => (t[k] as num).toDouble();
  return api.LiftSession(
    clientId: api.UuidValue.fromString(s.id),
    ownerId: '',
    calibrationClientId: s.calibrationId == null
        ? null
        : api.UuidValue.fromString(s.calibrationId!),
    startedAt: s.startedAt.toUtc(),
    endedAt: s.endedAt.toUtc(),
    mode: s.mode.name,
    view: s.view.name,
    flexionThreshold: th('flexion'),
    twistThreshold: th('twist'),
    lateralThreshold: th('lateral'),
    speedThreshold: th('speed'),
    exposureNeutralSec: s.exposureSec['neutral'] ?? 0,
    exposureModerateSec: s.exposureSec['moderate'] ?? 0,
    exposureAwkwardSec: s.exposureSec['awkward'] ?? 0,
    alertsFlexion: s.alertCounts['flexion'] ?? 0,
    alertsTwist: s.alertCounts['twist'] ?? 0,
    alertsLateral: s.alertCounts['lateral'] ?? 0,
    alertsSpeed: s.alertCounts['speed'] ?? 0,
    alertsStoop: s.alertCounts['stoop'] ?? 0,
    dataQualityFlags: s.dataQualityFlags,
    repCount: s.repCount,
    repsWithin: s.reps.where((r) => r.withinThresholds).length,
    uploadedAt: DateTime.now().toUtc(),
    reps: [
      for (final r in s.reps)
        api.RepRecord(
          liftSessionId: 0,
          idx: r.index,
          startMs: r.startMs.round(),
          durationMs: r.durationMs.round(),
          peakFlexion: r.peak.flexion,
          peakTwist: r.peak.twist,
          peakLateral: r.peak.lateral,
          peakSpeed: r.peak.speed,
          peakKneeFlexion: r.peak.kneeFlexion,
          flags: [for (final f in r.flags) f.name],
        ),
    ],
  );
}

api.CalibrationProfile calibrationToServer(PoseCalibration c) =>
    api.CalibrationProfile(
      clientId: api.UuidValue.fromString(c.id!),
      ownerId: '',
      view: c.view.name,
      facing: c.facing,
      uprightDeg: c.uprightDeg,
      shoulderTorsoRatio: c.shoulderTorsoRatio,
      hipTorsoRatio: c.hipTorsoRatio,
      twistOffsetDeg: c.twistOffsetDeg,
      meanLikelihood: c.meanLikelihood,
      createdAt: (c.createdAt ?? DateTime.now()).toUtc(),
    );

/// Uploads queued sessions when signed in. Uploads are idempotent on the
/// client UUID, so retries after a timeout never duplicate data.
class SyncService {
  final LocalStore store;
  final Future<void> Function(api.LiftSession) uploadSession;
  final Future<void> Function(api.CalibrationProfile) uploadCalibration;
  final bool Function() isSignedIn;
  int _failures = 0;
  Timer? _retry;
  bool _running = false;
  String? lastError;
  DateTime? lastSync;
  final _syncedCalibrations = <String>{};

  SyncService({
    required this.store,
    required this.uploadSession,
    required this.uploadCalibration,
    required this.isSignedIn,
  });

  int get pending => store.queue.length;

  /// Returns the number of sessions uploaded.
  Future<int> syncNow() async {
    if (_running || !isSignedIn()) return 0;
    _running = true;
    var n = 0;
    try {
      final byId = {for (final s in store.sessions) s.id: s};
      final cal = store.calibration;
      for (final id in [...store.queue]) {
        final s = byId[id];
        if (s == null) {
          await store.dequeue(id);
          continue;
        }
        if (cal != null &&
            cal.id != null &&
            s.calibrationId == cal.id &&
            !_syncedCalibrations.contains(cal.id)) {
          await uploadCalibration(calibrationToServer(cal));
          _syncedCalibrations.add(cal.id!);
        }
        await uploadSession(toServer(s));
        await store.dequeue(id);
        n++;
      }
      _failures = 0;
      lastError = null;
      lastSync = DateTime.now();
    } catch (e) {
      _failures++;
      lastError = e.toString();
      _scheduleRetry();
    } finally {
      _running = false;
    }
    return n;
  }

  /// Exponential backoff: 5 s, 10 s, ... capped at 10 min.
  Duration get nextDelay => Duration(
    seconds: math.min(600, 5 * math.pow(2, math.max(0, _failures - 1)).toInt()),
  );

  void _scheduleRetry() {
    _retry?.cancel();
    _retry = Timer(nextDelay, syncNow);
  }

  void dispose() => _retry?.cancel();
}
