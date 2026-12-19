import 'calibration.dart';
import 'pipeline.dart';

enum SessionMode { feedback, quiet }

/// Session summary uploaded to the backend (B-02). Contains no video and
/// no keypoints: only per-rep numbers.
class SessionSummary {
  final String id; // client-generated UUID, idempotency key
  final String? calibrationId;
  final CameraView view;
  final DateTime startedAt, endedAt;
  final SessionMode mode;
  final Map<String, Object> thresholds;
  final Map<String, double> exposureSec;
  final Map<String, int> alertCounts;
  final List<String> dataQualityFlags;
  final List<RepEvent> reps;

  SessionSummary({
    required this.id,
    required this.startedAt,
    required this.endedAt,
    required this.mode,
    required this.thresholds,
    required this.exposureSec,
    required this.alertCounts,
    required this.dataQualityFlags,
    required this.reps,
    this.calibrationId,
    this.view = CameraView.side,
  });

  factory SessionSummary.fromPipeline(
    PosePipeline p, {
    required String id,
    required DateTime startedAt,
    required DateTime endedAt,
    required SessionMode mode,
    required List<RepEvent> reps,
    String? calibrationId,
  }) =>
      SessionSummary(
        id: id,
        calibrationId: calibrationId,
        view: p.cal.view,
        startedAt: startedAt,
        endedAt: endedAt,
        mode: mode,
        thresholds: p.cfg.thresholdsJson(),
        exposureSec: p.exposure.toJson(),
        alertCounts: {
          for (final e in p.alertCounts.entries) e.key.name: e.value
        },
        dataQualityFlags: p.dataQualityFlags.toList(),
        reps: reps,
      );

  int get repCount => reps.length;
  double get percentWithin => reps.isEmpty
      ? 100
      : 100 * reps.where((r) => r.withinThresholds).length / reps.length;
  int flagged(Channel c) => reps.where((r) => r.flags.contains(c)).length;

  Map<String, Object?> toJson() => {
        'id': id,
        'calibrationId': calibrationId,
        'view': view.name,
        'startedAt': startedAt.toUtc().toIso8601String(),
        'endedAt': endedAt.toUtc().toIso8601String(),
        'mode': mode.name,
        'thresholds': thresholds,
        'exposureSec': exposureSec,
        'alertCounts': alertCounts,
        'dataQualityFlags': dataQualityFlags,
        'reps': reps.map((r) => r.toJson()).toList(),
      };

  factory SessionSummary.fromJson(Map<String, dynamic> j) {
    final reps = (j['reps'] as List).map((r) {
      final m = r as Map<String, dynamic>;
      final peak = RepPeak.fromJson(m['peak'] as Map<String, dynamic>);
      return RepEvent(
        m['index'] as int,
        (m['startMs'] as num).toDouble(),
        (m['durationMs'] as num).toDouble(),
        peak,
        (m['flags'] as List)
            .map((f) => Channel.values.byName(f as String))
            .toSet(),
      );
    }).toList();
    return SessionSummary(
      id: j['id'] as String,
      calibrationId: j['calibrationId'] as String?,
      view: CameraView.values.byName(j['view'] as String? ?? 'side'),
      startedAt: DateTime.parse(j['startedAt'] as String),
      endedAt: DateTime.parse(j['endedAt'] as String),
      mode: SessionMode.values.byName(j['mode'] as String),
      thresholds: (j['thresholds'] as Map).cast<String, Object>(),
      exposureSec: (j['exposureSec'] as Map)
          .map((k, v) => MapEntry(k as String, (v as num).toDouble())),
      alertCounts: (j['alertCounts'] as Map)
          .map((k, v) => MapEntry(k as String, v as int)),
      dataQualityFlags: (j['dataQualityFlags'] as List).cast<String>(),
      reps: reps,
    );
  }
}
