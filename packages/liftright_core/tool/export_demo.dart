// Runs the real PosePipeline on synthetic camera keypoints and writes the
// result as JSON for the PRD report's replay scope:
//   dart run tool/export_demo.dart > ../../report/demo_sessions.json
//
// The report replays these frames; it doesn't reimplement the pipeline, so
// what the page shows is what the Dart code (and its tests) compute.
import 'dart:convert';
import 'dart:io';

import 'package:liftright_core/liftright_core.dart';

const _fps = 30.0, _every = 2; // pipeline at 30 fps, export at 15 fps

Map<String, Object?> _scenario(String id, String label, String note,
    CameraSetup camera, List<LiftSpec> lifts, int seed) {
  final cal = synthCalibration(camera, seed: seed + 100);
  final script = LiftScript(lifts, leadS: 2);
  final synth = PoseSynth(script: script, camera: camera, seed: seed);
  final pipe = PosePipeline(cal: cal);
  final frames = <Map<String, Object?>>[];
  final reps = <Map<String, Object?>>[];
  var pendingAlerts = <String>{};
  RepEvent? pendingRep;
  var i = 0;
  for (final pf in synth.generate(fps: _fps)) {
    final f = pipe.push(pf);
    pendingAlerts.addAll(f.alerts.map((c) => c.name));
    if (f.rep != null) pendingRep = f.rep;
    if (i++ % _every != 0) continue;
    final truth = synth.truthAt(pf.tMs);
    double r1(double v) => (v * 10).roundToDouble() / 10;
    frames.add({
      't': pf.tMs.round(),
      'k': [
        for (final l in Lm.values) ...[
          pf.lm[l]!.x.round(),
          pf.lm[l]!.y.round(),
        ]
      ],
      'tr': f.tracking ? 1 : 0,
      'f': r1(f.flexion),
      'tw': r1(f.twist),
      'sp': r1(f.speed),
      if (f.lateral != null) 'la': r1(f.lateral!),
      if (f.kneeFlexion != null) 'kn': r1(f.kneeFlexion!),
      'truth': r1(truth.trunk),
      'on': [
        for (final e in f.active.entries)
          if (e.value) e.key.name
      ],
      if (pendingAlerts.isNotEmpty) 'al': pendingAlerts.toList(),
      if (pendingRep != null) 'rep': pendingRep.index,
    });
    if (pendingRep != null) reps.add(pendingRep.toJson());
    pendingAlerts = {};
    pendingRep = null;
  }
  return {
    'id': id,
    'label': label,
    'note': note,
    'view': cal.view.name,
    'fps': _fps / _every,
    'calibration': {
      'view': cal.view.name,
      'shoulderTorsoRatio': (cal.shoulderTorsoRatio * 100).round() / 100,
    },
    'alerts': {for (final e in pipe.alertCounts.entries) e.key.name: e.value},
    'reps': reps,
    'frames': frames,
  };
}

void main() {
  const cfg = PipelineConfig();
  final out = {
    'generatedBy': 'packages/liftright_core/tool/export_demo.dart',
    'landmarks': [for (final l in Lm.values) l.name],
    'thresholds': {
      'flexion': cfg.flexionThresholdDeg,
      'twist': cfg.twistThresholdDeg,
      'lateral': cfg.lateralThresholdDeg,
      'speed': cfg.speedThresholdDps,
      'stoopTrunk': cfg.stoopTrunkDeg,
      'stoopKnee': cfg.stoopKneeDeg,
    },
    'scenarios': [
      _scenario(
          'squat',
          'Knees bent',
          'Side view. Trunk to about 42°, knees bent. Stays within the default thresholds.',
          CameraSetup.side,
          List.filled(6, LiftSpec.squat),
          11),
      _scenario(
          'stoop',
          'Stoop',
          'Side view. Trunk to about 72° with straight knees: forward-bend and stoop cues.',
          CameraSetup.side,
          List.filled(6, LiftSpec.stoop),
          12),
      _scenario(
          'fast',
          'Fast',
          'Side view. Same depth as a normal lift, but down and up in under half a second: speed cues.',
          CameraSetup.side,
          List.filled(6, LiftSpec.fast),
          13),
      _scenario(
          'twist',
          'Twist',
          'Front view. 32° of trunk twist from the pose model\'s depth estimate. Twist is the least accurate channel.',
          CameraSetup.front,
          List.filled(6, LiftSpec.twisting),
          14),
      _scenario(
          'side',
          'Side bend',
          'Front view. 20° lateral bend: side-bend cues. Side bend is only measured from the front.',
          CameraSetup.front,
          List.filled(6, LiftSpec.sideBend),
          15),
      _scenario(
          'mixed',
          'Mixed',
          'Side view. One of each lift, with keypoint noise and the phone rolled 4°.',
          const CameraSetup(rollDeg: 4),
          const [
            LiftSpec.squat,
            LiftSpec.stoop,
            LiftSpec.fast,
            LiftSpec.squat,
            LiftSpec.twisting,
            LiftSpec.stoop
          ],
          16),
    ],
  };
  stdout.write(jsonEncode(out));
}
