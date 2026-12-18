import 'dart:typed_data';
import 'config.dart';
import 'math.dart';
import 'pipeline.dart';

enum SessionMode { feedback, quiet }

/// Session summary uploaded to the backend (B-02). Contains no raw IMU data.
class SessionSummary {
  final String id; // client-generated UUID, idempotency key
  final String? calibrationId;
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
  });

  factory SessionSummary.fromPipeline(
    LiftPipeline p, {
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
        startedAt: startedAt,
        endedAt: endedAt,
        mode: mode,
        thresholds: p.cfg.thresholdsJson(),
        exposureSec: p.exposure.toJson(),
        alertCounts: {for (final e in p.alertCounts.entries) e.key.name: e.value},
        dataQualityFlags: p.dataQualityFlags.toList(),
        reps: reps,
      );

  int get repCount => reps.length;
  double get percentWithin =>
      reps.isEmpty ? 100 : 100 * reps.where((r) => r.withinThresholds).length / reps.length;
  int flagged(Channel c) => reps.where((r) => r.flags.contains(c)).length;

  Map<String, Object?> toJson() => {
        'id': id,
        'calibrationId': calibrationId,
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
      final pk = m['peak'] as Map<String, dynamic>;
      final peak = RepPeak()
        ..inclination = (pk['inclination'] as num).toDouble()
        ..flexion = (pk['flexion'] as num).toDouble()
        ..twist = (pk['twist'] as num).toDouble()
        ..lateral = (pk['lateral'] as num).toDouble()
        ..speed = (pk['speed'] as num).toDouble()
        ..jerk = (pk['jerk'] as num).toDouble();
      return RepEvent(
        m['index'] as int,
        (m['startMs'] as num).toDouble(),
        (m['durationMs'] as num).toDouble(),
        peak,
        (m['flags'] as List).map((f) => Channel.values.byName(f as String)).toSet(),
      );
    }).toList();
    return SessionSummary(
      id: j['id'] as String,
      calibrationId: j['calibrationId'] as String?,
      startedAt: DateTime.parse(j['startedAt'] as String),
      endedAt: DateTime.parse(j['endedAt'] as String),
      mode: SessionMode.values.byName(j['mode'] as String),
      thresholds: (j['thresholds'] as Map).cast<String, Object>(),
      exposureSec: (j['exposureSec'] as Map)
          .map((k, v) => MapEntry(k as String, (v as num).toDouble())),
      alertCounts:
          (j['alertCounts'] as Map).map((k, v) => MapEntry(k as String, v as int)),
      dataQualityFlags: (j['dataQualityFlags'] as List).cast<String>(),
      reps: reps,
    );
  }
}

/// LiftRight sensor BLE protocol (firmware/ implements the other side).
///
/// Notify packet, little-endian: u16 seq, u8 count, then count x
/// [i16 ax, ay, az, gx, gy, gz]. Accel +-8 g (4096 LSB/g), gyro +-2000 dps
/// (16.4 LSB/dps). 100 Hz, 5 samples per packet -> 63 bytes, MTU >= 66.
class SensorProtocol {
  static const serviceUuid = '7a1f0001-5c3e-4b8a-9f00-1f7e11f71000';
  static const dataCharUuid = '7a1f0002-5c3e-4b8a-9f00-1f7e11f71000';
  static const controlCharUuid = '7a1f0003-5c3e-4b8a-9f00-1f7e11f71000';
  static const accLsbPerG = 4096.0;
  static const gyroLsbPerDps = 16.4;

  /// Control opcodes written to [controlCharUuid].
  static const opStart = 0x01, opStop = 0x02, opBlink = 0x03;

  static ({int seq, List<ImuSample> samples}) decode(Uint8List bytes) {
    if (bytes.length < 3) throw const FormatException('packet too short');
    final bd = ByteData.sublistView(bytes);
    final seq = bd.getUint16(0, Endian.little);
    final count = bd.getUint8(2);
    if (bytes.length != 3 + count * 12) {
      throw FormatException('bad length ${bytes.length} for $count samples');
    }
    final out = <ImuSample>[];
    for (var i = 0; i < count; i++) {
      final o = 3 + i * 12;
      double r(int k) => bd.getInt16(o + 2 * k, Endian.little).toDouble();
      out.add(ImuSample(
        Vec3(r(0), r(1), r(2)) * (gravity / accLsbPerG),
        Vec3(r(3), r(4), r(5)) * (deg2rad / gyroLsbPerDps),
      ));
    }
    return (seq: seq, samples: out);
  }

  static Uint8List encode(int seq, List<ImuSample> samples) {
    final bd = ByteData(3 + samples.length * 12);
    bd.setUint16(0, seq & 0xffff, Endian.little);
    bd.setUint8(2, samples.length);
    int c(double v) => v.round().clamp(-32768, 32767);
    for (var i = 0; i < samples.length; i++) {
      final s = samples[i], o = 3 + i * 12;
      final a = s.acc * (accLsbPerG / gravity), g = s.gyro * (gyroLsbPerDps / deg2rad);
      for (final (k, v) in [a.x, a.y, a.z, g.x, g.y, g.z].indexed) {
        bd.setInt16(o + 2 * k, c(v), Endian.little);
      }
    }
    return bd.buffer.asUint8List();
  }
}

/// Pairs two independent 100 Hz streams. Detects dropped packets via seq gaps
/// and keeps the streams aligned by dropping the oldest samples of the leading
/// stream when the lag exceeds [maxLag].
class SamplePairer {
  final int maxLag;
  final _t = <ImuSample>[], _p = <ImuSample>[];
  int? _lastSeqT, _lastSeqP;
  int droppedPackets = 0, resyncs = 0;
  SamplePairer({this.maxLag = 20});

  void addThorax(int seq, List<ImuSample> s) {
    _lastSeqT = _gap(_lastSeqT, seq);
    _t.addAll(s);
  }

  void addPelvis(int seq, List<ImuSample> s) {
    _lastSeqP = _gap(_lastSeqP, seq);
    _p.addAll(s);
  }

  int _gap(int? last, int seq) {
    if (last != null) {
      final d = (seq - last) & 0xffff;
      if (d > 1) droppedPackets += d - 1;
    }
    return seq;
  }

  List<(ImuSample, ImuSample)> drain() {
    final out = <(ImuSample, ImuSample)>[];
    while (_t.isNotEmpty && _p.isNotEmpty) {
      out.add((_t.removeAt(0), _p.removeAt(0)));
    }
    if (_t.length > maxLag) {
      _t.removeRange(0, _t.length - maxLag);
      resyncs++;
    }
    if (_p.length > maxLag) {
      _p.removeRange(0, _p.length - maxLag);
      resyncs++;
    }
    return out;
  }
}

/// Re-export so callers can build configs without another import.
typedef Config = PipelineConfig;
