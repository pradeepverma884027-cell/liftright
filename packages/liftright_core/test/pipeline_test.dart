import 'dart:math' as math;
import 'package:liftright_core/liftright_core.dart';
import 'package:test/test.dart';

class Run {
  final PosePipeline pipeline;
  final List<Frame> frames;
  final List<RepEvent> reps;
  final PoseSynth synth;
  Run(this.pipeline, this.frames, this.reps, this.synth);
  int alerts(Channel c) => frames.where((f) => f.alerts.contains(c)).length;
  double maxOf(double Function(Frame) g) => frames
      .where((f) => f.tracking)
      .map(g)
      .fold(0.0, (a, b) => math.max(a, b.abs()));
}

Run run(List<LiftSpec> lifts,
    {CameraSetup camera = CameraSetup.side,
    PipelineConfig cfg = const PipelineConfig(),
    PoseCalibration? cal,
    int seed = 7,
    double fps = 30,
    double jitterMs = 0}) {
  final c = cal ?? synthCalibration(camera);
  final synth =
      PoseSynth(script: LiftScript(lifts), camera: camera, seed: seed);
  final p = PosePipeline(cfg: cfg, cal: c);
  final frames = [
    for (final f in synth.generate(fps: fps, jitterMs: jitterMs)) p.push(f)
  ];
  return Run(
      p,
      frames,
      [
        for (final f in frames)
          if (f.rep != null) f.rep!
      ],
      synth);
}

void main() {
  group('calibration', () {
    test('side view detected, facing direction and camera roll recovered', () {
      final r = PoseCalibration.fromFrames(
          PoseSynth(camera: const CameraSetup(rollDeg: 6)).calibrationFrames());
      expect(r.ok, isTrue, reason: '${r.problems}');
      expect(r.calibration!.view, CameraView.side);
      expect(r.calibration!.facing, 1);
      expect(r.calibration!.uprightDeg.abs(), closeTo(6, 1.0));
      final l = PoseCalibration.fromFrames(
          PoseSynth(camera: const CameraSetup(bodyYawDeg: -90))
              .calibrationFrames());
      expect(l.calibration!.facing, -1);
    });

    test('front view detected', () {
      final r = PoseCalibration.fromFrames(
          PoseSynth(camera: CameraSetup.front).calibrationFrames());
      expect(r.calibration!.view, CameraView.front);
    });

    test('angled camera is rejected with advice', () {
      final r = PoseCalibration.fromFrames(
          PoseSynth(camera: const CameraSetup(bodyYawDeg: 45))
              .calibrationFrames());
      expect(r.ok, isFalse);
      expect(r.problems, contains(CalibrationProblem.angledView));
      expect(r.problems.first.advice, contains('side'));
    });

    test('moving lifter and hidden body are rejected', () {
      final moving = PoseSynth(script: LiftScript([LiftSpec.squat], leadS: 0))
          .generate(seconds: 3);
      expect(PoseCalibration.fromFrames(moving).problems,
          contains(CalibrationProblem.notStill));
      final hidden =
          PoseSynth(camera: const CameraSetup(dropout: 1)).calibrationFrames();
      expect(PoseCalibration.fromFrames(hidden).problems,
          [CalibrationProblem.notVisible]);
      expect(PoseCalibration.fromFrames(hidden.take(10).toList()).problems,
          [CalibrationProblem.notEnoughFrames]);
    });

    test('JSON round-trip', () {
      final c = synthCalibration(CameraSetup.side)
          .withId('c1', DateTime.utc(2026, 12, 19));
      final back = PoseCalibration.fromJson(c.toJson());
      expect(back.toJson(), c.toJson());
    });
  });

  group('side view', () {
    test('standing still 30 s: no alerts, no reps', () {
      final synth = PoseSynth(camera: CameraSetup.side, seed: 3);
      final p = PosePipeline(cal: synthCalibration(CameraSetup.side));
      final frames = [
        for (var i = 0; i < 900; i++)
          p.push(synth.frameAt(i * 1000 / 30, state: const BodyState()))
      ];
      expect(frames.expand((f) => f.alerts), isEmpty);
      expect(p.repCount, 0);
      expect(frames.last.flexion.abs(), lessThan(3));
    });

    test(
        'squat lift: peak trunk flexion within ±4° of truth, knees seen as bent',
        () {
      final r = run([LiftSpec.squat]);
      expect(r.reps, hasLength(1));
      expect(r.reps.single.peak.flexion, closeTo(LiftSpec.squat.trunkPeak, 4));
      expect(
          r.reps.single.peak.kneeFlexion, closeTo(LiftSpec.squat.kneePeak, 8));
      expect(r.reps.single.flags, isEmpty, reason: 'within default thresholds');
      expect(r.reps.single.peak.lateral, isNull,
          reason: 'side view cannot see side bend');
    });

    test('camera roll is removed by calibration', () {
      final cam = const CameraSetup(rollDeg: -8);
      final r = run([LiftSpec.squat], camera: cam);
      expect(r.reps.single.peak.flexion, closeTo(LiftSpec.squat.trunkPeak, 4));
    });

    test('lifter facing image-left measures the same', () {
      final r =
          run([LiftSpec.squat], camera: const CameraSetup(bodyYawDeg: -90));
      expect(r.reps.single.peak.flexion, closeTo(LiftSpec.squat.trunkPeak, 4));
    });

    test('stoop (knees straight, trunk forward): stoop and flexion cues', () {
      final r = run([LiftSpec.stoop]);
      expect(r.alerts(Channel.stoop), 1);
      expect(r.alerts(Channel.flexion), 1);
      expect(
          r.reps.single.flags, containsAll([Channel.stoop, Channel.flexion]));
    });

    test('speed: fast lift cues, slow lift does not', () {
      expect(run([LiftSpec.fast]).alerts(Channel.speed), 1);
      expect(run([LiftSpec.squat]).alerts(Channel.speed), 0);
    });

    test('twist from depth estimate within ±7° (provisional channel)', () {
      final r = run([LiftSpec.twisting]);
      expect(r.reps.single.peak.twist, closeTo(LiftSpec.twisting.twistPeak, 7));
      expect(r.reps.single.flags, contains(Channel.twist));
    });

    test('10-lift session: 10 reps, exposure bands filled', () {
      final lifts = [
        for (var i = 0; i < 10; i++) i.isEven ? LiftSpec.squat : LiftSpec.stoop
      ];
      final r = run(lifts, seed: 11);
      expect(r.pipeline.repCount, 10);
      final e = r.pipeline.exposure;
      expect(e.neutral, greaterThan(0));
      expect(e.moderate, greaterThan(0));
      expect(e.awkward, greaterThan(0), reason: 'stoops pass 60°');
    });

    test('irregular frame timing (24-36 fps) still counts reps correctly', () {
      final r = run([LiftSpec.squat, LiftSpec.stoop, LiftSpec.squat],
          jitterMs: 8, fps: 30);
      expect(r.pipeline.repCount, 3);
      expect(r.reps[1].peak.flexion, closeTo(LiftSpec.stoop.trunkPeak, 5));
    });
  });

  group('front view', () {
    test('side bend measured and flagged', () {
      final r = run([LiftSpec.sideBend], camera: CameraSetup.front);
      expect(r.reps.single.peak.lateral,
          closeTo(LiftSpec.sideBend.lateralPeak, 4));
      expect(r.reps.single.flags, contains(Channel.lateral));
    });

    test('flexion from foreshortening within ±7°', () {
      final r =
          run([LiftSpec.squat, LiftSpec.stoop], camera: CameraSetup.front);
      expect(r.reps, hasLength(2));
      expect(r.reps[0].peak.flexion, closeTo(LiftSpec.squat.trunkPeak, 7));
      expect(r.reps[1].peak.flexion, closeTo(LiftSpec.stoop.trunkPeak, 7));
    });

    test('standing still 60 s: depth noise never causes a twist cue', () {
      final synth = PoseSynth(camera: CameraSetup.front, seed: 21);
      final p = PosePipeline(cal: synthCalibration(CameraSetup.front));
      for (var i = 0; i < 1800; i++) {
        p.push(synth.frameAt(i * 1000 / 30, state: const BodyState()));
      }
      expect(p.alertCounts.values.every((n) => n == 0), isTrue,
          reason: '${p.alertCounts}');
    });

    test('twist measured in front view too', () {
      final r = run([LiftSpec.twisting], camera: CameraSetup.front);
      expect(r.reps.single.peak.twist, closeTo(LiftSpec.twisting.twistPeak, 7));
    });

    test('stoop is never claimed from the front (knees not measurable)', () {
      final r = run([LiftSpec.stoop], camera: CameraSetup.front);
      expect(r.alerts(Channel.stoop), 0);
      expect(r.reps.single.peak.kneeFlexion, isNull);
    });
  });

  group('alert hygiene and data quality', () {
    test('debounce: a 100 ms spike does not alert', () {
      final cal = synthCalibration(CameraSetup.side);
      final synth = PoseSynth(camera: CameraSetup.side);
      final p = PosePipeline(
          cal: cal, cfg: const PipelineConfig(filterMinCutoffHz: 20));
      var alerts = 0;
      for (var i = 0; i < 120; i++) {
        final t = i * 1000 / 30;
        final spike = t >= 1000 && t < 1100;
        alerts += p
            .push(synth.frameAt(t,
                state: BodyState(trunk: spike ? 70 : 0, knee: 0)))
            .alerts
            .length;
      }
      expect(alerts, 0);
    });

    test('refractory: two quick stoops cue once, far-apart ones twice', () {
      const quick = LiftSpec(
          trunkPeak: 72,
          kneePeak: 5,
          descendS: 0.5,
          ascendS: 0.5,
          holdS: 0.2,
          restS: 0.2);
      expect(run([quick, quick]).alerts(Channel.stoop), 1);
      expect(run([LiftSpec.stoop, LiftSpec.stoop]).alerts(Channel.stoop), 2);
    });

    test('lost tracking: no cues, rep abandoned, flagged', () {
      final cal = synthCalibration(CameraSetup.side);
      final synth = PoseSynth(
          script: LiftScript([LiftSpec.stoop]), camera: CameraSetup.side);
      final hidden = PoseSynth(
          script: LiftScript([LiftSpec.stoop]),
          camera: const CameraSetup(dropout: 1));
      final p = PosePipeline(cal: cal);
      final frames = <Frame>[];
      for (final f in synth.generate()) {
        final lost =
            f.tMs > 2600 && f.tMs < 4600; // walked out of frame mid-lift
        frames.add(p.push(lost ? hidden.frameAt(f.tMs) : f));
      }
      expect(frames.where((f) => !f.tracking), isNotEmpty);
      expect(frames.where((f) => !f.tracking).expand((f) => f.alerts), isEmpty);
      expect(p.repCount, 0);
      expect(p.dataQualityFlags,
          containsAll(['tracking_lost', 'rep_dropped_tracking']));
    });

    test('single-frame left/right swap by the pose model does not spike twist',
        () {
      final cal = synthCalibration(CameraSetup.front);
      final synth = PoseSynth(camera: CameraSetup.front);
      final p = PosePipeline(cal: cal);
      var maxTwist = 0.0;
      for (var i = 0; i < 90; i++) {
        var f = synth.frameAt(i * 1000 / 30, state: const BodyState());
        if (i == 45) {
          f = PoseFrame(f.tMs, {
            ...f.lm,
            Lm.leftShoulder: f.lm[Lm.rightShoulder]!,
            Lm.rightShoulder: f.lm[Lm.leftShoulder]!,
          });
        }
        maxTwist = math.max(maxTwist, p.push(f).twist.abs());
      }
      expect(maxTwist, lessThan(8));
      expect(maxTwist, isNot(isNaN));
    });

    test('lifter turning to face the camera after side calibration is flagged',
        () {
      final p = PosePipeline(cal: synthCalibration(CameraSetup.side));
      final turned = PoseSynth(camera: CameraSetup.front);
      for (var i = 0; i < 120; i++) {
        p.push(turned.frameAt(i * 1000 / 30, state: const BodyState()));
      }
      expect(p.dataQualityFlags, contains('view_changed'));
    });

    test('disabled channel never alerts or flags (S-01)', () {
      final cfg = const PipelineConfig()
          .withThresholds(flexionEnabled: false, stoopEnabled: false);
      final r = run([LiftSpec.stoop], cfg: cfg);
      expect(r.alerts(Channel.flexion) + r.alerts(Channel.stoop), 0);
      expect(r.reps.single.flags, isNot(contains(Channel.flexion)));
    });

    test('threshold sliders clamp to allowed ranges (S-01)', () {
      final c = const PipelineConfig()
          .withThresholds(flexion: 5, twist: 99, lateral: 1, speed: 1000);
      expect(c.flexionThresholdDeg, PipelineConfig.flexionRange.$1);
      expect(c.twistThresholdDeg, PipelineConfig.twistRange.$2);
      expect(c.lateralThresholdDeg, PipelineConfig.lateralRange.$1);
      expect(c.speedThresholdDps, PipelineConfig.speedRange.$2);
    });

    test('ring buffer keeps the last 10 s of keypoints only (F-08)', () {
      final r =
          run([LiftSpec.squat, LiftSpec.squat, LiftSpec.squat, LiftSpec.squat]);
      final ring = r.pipeline.ringBuffer;
      expect(ring.last.tMs - ring.first.tMs, lessThanOrEqualTo(10000));
      expect(ring.length, greaterThan(250));
    });
  });

  test('NIOSH RWL reference values', () {
    expect(nioshRwl(hCm: 25, vCm: 75, dCm: 25, asymmetryDeg: 0).rwl,
        closeTo(23, 1e-9));
    final t = nioshRwl(hCm: 25, vCm: 75, dCm: 25, asymmetryDeg: 45, loadKg: 23);
    expect(t.am, closeTo(1 - 0.0032 * 45, 1e-12));
    expect(t.liftingIndex, greaterThan(1));
    expect(t.label, isNot(contains('safe')));
  });

  test('session summary JSON round-trip carries no keypoints or video', () {
    final r = run([LiftSpec.stoop, LiftSpec.squat]);
    final s = SessionSummary.fromPipeline(r.pipeline,
        id: '00000000-0000-4000-8000-000000000001',
        startedAt: DateTime.utc(2026, 12, 19, 9),
        endedAt: DateTime.utc(2026, 12, 19, 9, 1),
        mode: SessionMode.feedback,
        reps: r.reps);
    final j = s.toJson();
    final text = j.toString();
    expect(text, isNot(contains('lm')));
    expect(text, isNot(contains('leftShoulder')));
    final back = SessionSummary.fromJson(j);
    expect(back.toJson().toString(), text);
    expect(back.view, CameraView.side);
    expect(back.repCount, 2);
    expect(back.flagged(Channel.stoop), 1);
    expect(back.percentWithin, 50);
  });

  test('pose frame JSON round-trip (local replay)', () {
    final f = PoseSynth().frameAt(123);
    final back = PoseFrame.fromJson(f.toJson());
    expect(back.lm[Lm.leftHip]!.x, f.lm[Lm.leftHip]!.x);
    expect(back.tMs, 123);
  });
}
