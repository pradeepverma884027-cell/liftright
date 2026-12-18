import 'dart:math' as math;
import 'package:liftright_core/liftright_core.dart';
import 'package:test/test.dart';

const biasT = Vec3(0.012, -0.008, 0.015);
const biasP = Vec3(-0.010, 0.006, -0.011);

class Run {
  final List<(Frame, Pose)> frames;
  final LiftPipeline pipeline;
  Run(this.frames, this.pipeline);
  List<RepEvent> get reps => [for (final f in frames) if (f.$1.rep != null) f.$1.rep!];
  int alerts(Channel c) => frames.where((f) => f.$1.alerts.contains(c)).length;
  double maxAbs(double Function(Frame) k, [int skip = 0]) =>
      frames.skip(skip).map((f) => k(f.$1).abs()).fold(0.0, math.max);
}

PairCalibration calibrate(SynthOptions o) {
  final rec = calibrationRecording(o);
  return PairCalibration(
    SensorCalibration.fromRecording(
        [for (final s in rec.still) s.thorax], [for (final s in rec.bend) s.thorax]),
    SensorCalibration.fromRecording(
        [for (final s in rec.still) s.pelvis], [for (final s in rec.bend) s.pelvis]),
  );
}

Run run(List<LiftSpec> lifts,
    {SynthOptions opts = const SynthOptions(),
    double? duration,
    PipelineConfig cfg = const PipelineConfig()}) {
  final sc = LiftScript(lifts);
  final data = SynthGenerator(sc.at, opts: opts).generate(duration ?? sc.total + 1);
  final p = LiftPipeline(cfg: cfg, cal: calibrate(opts));
  return Run([for (final d in data) (p.push(d.thorax, d.pelvis), d.truth)], p);
}

const biased = SynthOptions(thoraxBias: biasT, pelvisBias: biasP);

void main() {
  test('calibration recovers gyro bias and reports good quality', () {
    final rec = calibrationRecording(const SynthOptions(thoraxBias: biasT, seed: 3));
    final cal = SensorCalibration.fromRecording(
        [for (final s in rec.still) s.thorax], [for (final s in rec.bend) s.thorax]);
    for (var i = 0; i < 3; i++) {
      expect((cal.bias[i] - biasT[i]).abs(), lessThan(0.002));
    }
    expect(cal.quality.ok, isTrue);
    expect(cal.quality.headingResolved, isTrue);
  });

  test('calibration rejects a non-static recording', () {
    final rec = calibrationRecording();
    final cal = SensorCalibration.fromRecording([for (final s in rec.bend) s.thorax]);
    expect(cal.quality.ok, isFalse);
  });

  test('calibration JSON round-trip', () {
    final cal = calibrate(biased).thorax;
    final back = SensorCalibration.fromJson(
        Map<String, dynamic>.from(cal.toJson()));
    expect(back.bias.x, closeTo(cal.bias.x, 1e-12));
    expect(back.mount.w, closeTo(cal.mount.w, 1e-12));
  });

  test('static 60 s with bias: no drift, no alerts', () {
    final r = run([], opts: biased, duration: 60);
    expect(r.maxAbs((f) => f.flexion, 500), lessThan(1.5));
    expect(r.maxAbs((f) => f.lateral, 500), lessThan(1.5));
    expect(r.maxAbs((f) => f.twist, 500), lessThan(2));
    expect(r.frames.fold<int>(0, (n, f) => n + f.$1.alerts.length), 0);
    expect(r.pipeline.slipSuspected, isFalse);
  });

  test('hip hinge: flexion and inclination within ±3 deg of truth', () {
    final r = run([const LiftSpec(thoraxPeak: 70, pelvisPeak: 45, descendS: 1.5, ascendS: 1.5)],
        opts: biased);
    for (final (f, t) in r.frames) {
      expect((f.flexion - (t.thorax.pitch - t.pelvis.pitch)).abs(), lessThan(3));
      expect((f.inclination - t.thorax.pitch).abs(), lessThan(3));
    }
    expect(r.alerts(Channel.flexion), 0);
    expect(r.reps.length, 1);
  });

  test('stoop triggers exactly one flexion alert', () {
    final r = run([const LiftSpec(thoraxPeak: 75, pelvisPeak: 20)], opts: biased);
    expect(r.alerts(Channel.flexion), 1);
    expect(r.reps.single.flags, contains(Channel.flexion));
    expect(r.reps.single.peak.flexion, closeTo(55, 3));
  });

  test('twist within ±5 deg, magnetometer-free', () {
    final r = run([const LiftSpec(thoraxPeak: 50, pelvisPeak: 30, twistPeak: 25)], opts: biased);
    expect(r.reps.single.peak.twist, closeTo(25, 5));
    expect(r.reps.single.flags, contains(Channel.twist));
  });

  test('lateral bend against gravity', () {
    final r = run([const LiftSpec(thoraxPeak: 40, pelvisPeak: 25, lateralPeak: 15)]);
    expect(r.reps.single.peak.lateral, closeTo(15, 3));
    expect(r.reps.single.flags, contains(Channel.lateral));
  });

  test('speed: fast alerts, slow does not', () {
    expect(run([const LiftSpec(thoraxPeak: 60, pelvisPeak: 40, descendS: 0.6, ascendS: 0.6)])
        .alerts(Channel.speed), greaterThanOrEqualTo(1));
    expect(run([const LiftSpec(thoraxPeak: 60, pelvisPeak: 40, descendS: 2, ascendS: 2)])
        .alerts(Channel.speed), 0);
  });

  test('10-lift session counts 10 reps and fills exposure bands', () {
    final lifts = [
      for (var i = 0; i < 10; i++)
        LiftSpec(
            thoraxPeak: 50.0 + (i % 3) * 10,
            pelvisPeak: 30.0 + (i % 2) * 10,
            twistPeak: i % 4 == 0 ? 20 : 0)
    ];
    final r = run(lifts, opts: biased);
    expect(r.reps.length, 10);
    expect(r.pipeline.exposure.neutral, greaterThan(0));
    expect(r.pipeline.exposure.moderate, greaterThan(0));
  });

  test('debounce: 100 ms spike does not alert', () {
    final r = run([const LiftSpec(thoraxPeak: 45, pelvisPeak: 5, descendS: 0.25, holdS: 0, ascendS: 0.25)]);
    final above = r.frames.where((f) => f.$1.flexion > 30).length;
    expect(above, inExclusiveRange(0, 20));
    expect(r.alerts(Channel.flexion), 0);
  });

  test('refractory: far-apart reps alert twice', () {
    final far = run([const LiftSpec(thoraxPeak: 75, pelvisPeak: 20, restS: 3),
      const LiftSpec(thoraxPeak: 75, pelvisPeak: 20)]);
    final close = run([
      const LiftSpec(thoraxPeak: 75, pelvisPeak: 20, restS: 0.2, descendS: 0.8, ascendS: 0.8, holdS: 0),
      const LiftSpec(thoraxPeak: 75, pelvisPeak: 20, descendS: 0.8, ascendS: 0.8, holdS: 0),
    ]);
    expect(far.alerts(Channel.flexion), 2);
    expect(close.alerts(Channel.flexion), lessThanOrEqualTo(2));
  });

  test('mounting misalignment removed by calibration', () {
    const o = SynthOptions(
        thoraxMount: SegmentPose(20, 12, -5),
        pelvisMount: SegmentPose(-15, -8, 6),
        thoraxBias: biasT,
        pelvisBias: biasP);
    final r = run([const LiftSpec(thoraxPeak: 70, pelvisPeak: 40)], opts: o);
    expect(r.reps.single.peak.flexion, closeTo(30, 3.5));
    expect(r.reps.single.peak.lateral, lessThan(4));
  });

  test('disabled channel never alerts or flags (S-01)', () {
    final r = run([const LiftSpec(thoraxPeak: 75, pelvisPeak: 20)],
        cfg: const PipelineConfig(flexionEnabled: false));
    expect(r.alerts(Channel.flexion), 0);
    expect(r.reps.single.flags, isNot(contains(Channel.flexion)));
  });

  test('threshold sliders clamp to safe ranges (S-01)', () {
    final c = const PipelineConfig().withThresholds(flexion: 5, twist: 99, speed: 1000);
    expect(c.flexionThresholdDeg, 15);
    expect(c.twistThresholdDeg, 30);
    expect(c.speedThresholdDps, 240);
  });

  test('slip detection flags a pelvis sensor that rotated after calibration (F-06)', () {
    // calibrate with a straight mount, then stream data from a sensor tilted 12 deg
    final cal = calibrate(const SynthOptions());
    final sc = LiftScript([]);
    final data = SynthGenerator(sc.at,
            opts: const SynthOptions(pelvisMount: SegmentPose(0, 12, 0)))
        .generate(5);
    final p = LiftPipeline(cal: cal);
    for (final d in data) {
      p.push(d.thorax, d.pelvis);
    }
    expect(p.slipSuspected, isTrue);
    expect(p.dataQualityFlags, contains('possible_sensor_slip'));
  });

  test('ring buffer keeps the last 10 s of raw samples (F-08)', () {
    final r = run([], duration: 15);
    expect(r.pipeline.ringBuffer.length, 1000);
    expect(r.pipeline.ringBuffer.last.tMs, closeTo(15000, 1));
  });

  test('NIOSH RWL reference values', () {
    expect(nioshRwl(hCm: 25, vCm: 75, dCm: 25, asymmetryDeg: 0).rwl, closeTo(23, 1e-9));
    final t = nioshRwl(hCm: 25, vCm: 75, dCm: 25, asymmetryDeg: 45, loadKg: 23);
    expect(t.am, closeTo(1 - 0.0032 * 45, 1e-12));
    expect(t.liftingIndex, greaterThan(1));
    expect(t.label, isNot(contains('safe')));
  });

  test('session summary JSON round-trip carries no raw data', () {
    final r = run([const LiftSpec(thoraxPeak: 75, pelvisPeak: 20), const LiftSpec()]);
    final s = SessionSummary.fromPipeline(r.pipeline,
        id: '00000000-0000-4000-8000-000000000001',
        startedAt: DateTime.utc(2026, 12, 18, 9),
        endedAt: DateTime.utc(2026, 12, 18, 9, 1),
        mode: SessionMode.feedback,
        reps: r.reps);
    final j = s.toJson();
    expect(j.keys, isNot(contains('raw')));
    final back = SessionSummary.fromJson(Map<String, dynamic>.from(
        // simulate wire JSON
        _deep(j) as Map));
    expect(back.repCount, 2);
    expect(back.flagged(Channel.flexion), 1);
    expect(back.percentWithin, 50);
  });

  test('BLE protocol encode/decode round-trip within quantisation', () {
    final s = ImuSample(const Vec3(0.3, -1.2, 9.81), const Vec3(0.5, -0.25, 1.0));
    final pkt = SensorProtocol.encode(65535, [s, s, s, s, s]);
    expect(pkt.length, 63);
    final d = SensorProtocol.decode(pkt);
    expect(d.seq, 65535);
    expect(d.samples.length, 5);
    expect(d.samples.first.acc.z, closeTo(9.81, 0.003));
    expect(d.samples.first.gyro.x, closeTo(0.5, 0.002));
    expect(() => SensorProtocol.decode(pkt.sublist(0, 20)), throwsFormatException);
  });

  test('sample pairer aligns streams, counts drops and resyncs', () {
    final s = ImuSample(Vec3.zero, Vec3.zero);
    final p = SamplePairer(maxLag: 10);
    p.addThorax(1, List.filled(5, s));
    p.addPelvis(1, List.filled(5, s));
    expect(p.drain().length, 5);
    p.addThorax(2, List.filled(5, s));
    p.addThorax(5, List.filled(10, s)); // seq 3,4 dropped
    expect(p.droppedPackets, 2);
    p.drain();
    expect(p.resyncs, 1);
  });
}

Object? _deep(Object? o) {
  if (o is Map) return {for (final e in o.entries) e.key as String: _deep(e.value)};
  if (o is List) return o.map(_deep).toList();
  return o;
}
