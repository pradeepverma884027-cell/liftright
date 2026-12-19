import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liftright_core/liftright_core.dart';

import '../theme.dart';
import 'pose_source.dart';

/// What the simulated lifter does.
enum SimScenario { stand, squat, stoop, twist, sideBend, fast, mixed }

/// Streams synthetic keypoints at 30 fps in real time, rendered by the same
/// 3D skeleton + camera model the core tests use (noise, depth noise).
class SimulatedPoseSource implements PoseSource {
  final _frames = StreamController<PoseFrame>.broadcast();
  @override
  final ValueNotifier<SourceState> state = ValueNotifier(SourceState.idle);
  CameraSetup camera;
  SimScenario _scenario = SimScenario.stand;
  PoseSynth? _synth;
  Timer? _timer;
  int _seed = 1;
  final double _t0 = DateTime.now().microsecondsSinceEpoch / 1000;
  double _last = -1, _scriptStart = 0;

  SimulatedPoseSource({this.camera = CameraSetup.side});

  static const fps = 30.0;
  @override
  String get label => 'Demo lifter (simulated camera)';
  @override
  bool get isSimulated => true;
  @override
  Stream<PoseFrame> get frames => _frames.stream;
  @override
  String? get error => null;
  @override
  Size get imageSize => const Size(720, 1000);
  @override
  bool get mirrored => false;
  SimScenario get scenario => _scenario;

  double get _nowMs => DateTime.now().microsecondsSinceEpoch / 1000;

  void setView(CameraSetup c) {
    camera = c;
    setScenario(_scenario);
  }

  /// Switch what the virtual lifter does; the script restarts now.
  void setScenario(SimScenario s) {
    _scenario = s;
    _seed++;
    final lifts = switch (s) {
      SimScenario.stand => const <LiftSpec>[],
      SimScenario.squat => List.filled(200, LiftSpec.squat),
      SimScenario.stoop => List.filled(200, LiftSpec.stoop),
      SimScenario.twist => List.filled(200, LiftSpec.twisting),
      SimScenario.sideBend => List.filled(200, LiftSpec.sideBend),
      SimScenario.fast => List.filled(200, LiftSpec.fast),
      SimScenario.mixed => [
        for (var i = 0; i < 200; i++)
          [
            LiftSpec.squat,
            LiftSpec.stoop,
            LiftSpec.twisting,
            LiftSpec.fast,
            LiftSpec.sideBend,
          ][i % 5],
      ],
    };
    _synth = PoseSynth(
      script: LiftScript(lifts, leadS: 0.8),
      camera: camera,
      seed: _seed,
    );
    _scriptStart =
        _nowMs - _t0; // restart the lift script, keep frame time monotonic
  }

  @override
  Future<void> start() async {
    if (_timer != null) return;
    if (_synth == null) setScenario(_scenario);
    _timer = Timer.periodic(const Duration(milliseconds: 33), (_) {
      // Wall-clock timing: emit every 30 fps frame that is due, so frame
      // times stay real even when timer ticks are late or bunched.
      final now = _nowMs - _t0;
      if (_last < 0 || now - _last > 1000) _last = now - 1000 / fps;
      while (_last + 1000 / fps <= now) {
        _last += 1000 / fps;
        final f = _synth!.frameAt(_last - _scriptStart);
        _frames.add(PoseFrame(_last, f.lm));
      }
    });
    state.value = SourceState.running;
  }

  @override
  Future<void> stop() async {
    _timer?.cancel();
    _timer = null;
    state.value = SourceState.idle;
  }

  @override
  Widget buildPreview(BuildContext context) => Container(
    color: Scope.bg,
    alignment: Alignment.topLeft,
    padding: const EdgeInsets.all(8),
    child: Text('DEMO · no camera in use', style: labelStyle),
  );

  @override
  Future<void> dispose() async {
    await stop();
    await _frames.close();
  }
}
