import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liftright_core/liftright_core.dart';

import '../pose/pose_source.dart';
import '../pose/simulated_pose_source.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/scope_widgets.dart';
import '../widgets/skeleton_view.dart';

enum _Step { framing, countdown, capturing, done, failed }

/// F-01/F-02: place the phone, check the body is in view, then stand still
/// for 3 s while LiftRight records the neutral posture and camera angle.
class SetupScreen extends StatefulWidget {
  /// Seconds to walk into place before capture starts.
  static int countdownSeconds = 3;
  const SetupScreen({super.key});
  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  static const captureMs = 3000.0;
  _Step _step = _Step.framing;
  StreamSubscription<PoseFrame>? _sub;
  PoseFrame? _last;
  final _captured = <PoseFrame>[];
  double? _captureStart;
  int _count = 0;
  Timer? _countdown;
  CalibrationResult? _result;
  late AppState _app;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _app = AppScope.of(context);
    final src = _app.source;
    if (src is SimulatedPoseSource) src.setScenario(SimScenario.stand);
    _sub = src.frames.listen(_onFrame);
    src.start().then((_) => mounted ? setState(() {}) : null);
  }

  void _onFrame(PoseFrame f) {
    _last = f;
    if (_step == _Step.capturing) {
      _captureStart ??= f.tMs;
      _captured.add(f);
      if (f.tMs - _captureStart! >= captureMs) _finish();
    }
    if (mounted) setState(() {});
  }

  void _begin() {
    _captured.clear();
    _captureStart = null;
    _result = null;
    _count = SetupScreen.countdownSeconds;
    setState(() => _step = _Step.countdown);
    _app.cues.say('Get into place');
    _countdown = Timer.periodic(const Duration(seconds: 1), (t) {
      _count--;
      if (_count <= 0) {
        t.cancel();
        _app.cues.say('Stand still');
        setState(() => _step = _Step.capturing);
      } else {
        setState(() {});
      }
    });
  }

  Future<void> _finish() async {
    final r = PoseCalibration.fromFrames(List.of(_captured), _app.config);
    _result = r;
    if (r.ok) {
      await _app.saveCalibration(r.calibration!);
      _app.cues.say('Calibrated');
      setState(() => _step = _Step.done);
    } else {
      setState(() => _step = _Step.failed);
    }
  }

  @override
  void dispose() {
    _countdown?.cancel();
    _sub?.cancel();
    _app.source.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final src = _app.source;
    final vis = visibility(_last, _app.config.minLikelihood);
    final progress = switch (_step) {
      _Step.capturing =>
        _captured.isEmpty
            ? 0.0
            : ((_captured.last.tMs - _captured.first.tMs) / captureMs).clamp(
                0.0,
                1.0,
              ),
      _Step.done => 1.0,
      _ => 0.0,
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Camera setup')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionHeader('PLACE THE PHONE', 'Side-on view works best'),
          const _Tip(
            Icons.straighten,
            'Stand the phone 2–4 m away at about hip height, held steady and level.',
          ),
          const _Tip(
            Icons.accessibility_new,
            'Point it at your side for the best bend, speed and knee readings. Point it at your front if side bend matters more.',
          ),
          const _Tip(
            Icons.fit_screen,
            'Your whole body, head to feet, should stay in the picture while you lift.',
          ),
          const _Tip(
            Icons.lock_outline,
            'Video stays on this phone and is never saved. Only body-point positions are used.',
          ),
          const SizedBox(height: 12),
          ValueListenableBuilder<SourceState>(
            valueListenable: src.state,
            builder: (context, s, _) => s == SourceState.error
                ? Text(
                    src.error ?? 'Camera unavailable',
                    style: const TextStyle(color: Scope.error),
                  )
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 360),
                      child: SkeletonView(
                        source: src,
                        pose: _last,
                        minLikelihood: _app.config.minLikelihood,
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Seen('Trunk', vis.trunk),
              const SizedBox(width: 16),
              _Seen('Knees & ankles', vis.legs),
            ],
          ),
          if (src is SimulatedPoseSource) ...[
            const SizedBox(height: 8),
            Text('DEMO CAMERA POSITION', style: labelStyle),
            Wrap(
              spacing: 6,
              children: [
                for (final (name, cam) in [
                  ('Side', CameraSetup.side),
                  ('Front', CameraSetup.front),
                ])
                  ChoiceChip(
                    label: Text(name),
                    selected: src.camera == cam,
                    onSelected:
                        _step == _Step.framing ||
                            _step == _Step.failed ||
                            _step == _Step.done
                        ? (_) => setState(() {
                            src.setView(cam);
                            src.setScenario(SimScenario.stand);
                          })
                        : null,
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          if (_step == _Step.countdown)
            Center(
              child: Text(
                '$_count',
                style: monoStyle.copyWith(fontSize: 56, color: Scope.accent),
              ),
            ),
          if (_step == _Step.capturing) ...[
            const Center(
              child: Text(
                'Stand tall and still',
                style: TextStyle(fontSize: 20),
              ),
            ),
            const SizedBox(height: 8),
          ],
          LinearProgressIndicator(
            value: progress,
            color: Scope.accent,
            backgroundColor: Scope.surface2,
          ),
          const SizedBox(height: 16),
          if (_step == _Step.framing || _step == _Step.failed)
            FilledButton(
              key: const Key('setup.calibrate'),
              onPressed: src.state.value == SourceState.error ? null : _begin,
              child: Text(_step == _Step.failed ? 'TRY AGAIN' : 'CALIBRATE'),
            ),
          if (_step == _Step.failed && _result != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Calibration did not work',
                      style: TextStyle(
                        color: Scope.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    for (final p in _result!.problems)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text('• ${p.advice}'),
                      ),
                  ],
                ),
              ),
            ),
          if (_step == _Step.done && _result?.calibration != null) ...[
            _Result(_result!.calibration!),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('setup.done'),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('DONE'),
            ),
          ],
        ],
      ),
    );
  }
}

class _Tip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Tip(this.icon, this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Scope.accent),
        const SizedBox(width: 10),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

class _Seen extends StatelessWidget {
  final String label;
  final bool ok;
  const _Seen(this.label, this.ok);
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        ok ? Icons.check_circle : Icons.radio_button_unchecked,
        size: 18,
        color: ok ? Scope.accent : Scope.muted,
      ),
      const SizedBox(width: 4),
      Text(label, style: labelStyle.copyWith(letterSpacing: 0)),
    ],
  );
}

class _Result extends StatelessWidget {
  final PoseCalibration cal;
  const _Result(this.cal);
  @override
  Widget build(BuildContext context) {
    final side = cal.view == CameraView.side;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Calibration OK · ${side ? 'side' : 'front'} view',
              style: const TextStyle(
                color: Scope.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              side
                  ? 'Measures: forward bend, bending speed, knee bend (stooping) and twist (approximate). '
                        'Side bend needs a front view.'
                  : 'Measures: side bend, forward bend (less precise from the front) and twist (approximate). '
                        'Stooping needs a side view.',
            ),
            const SizedBox(height: 6),
            Text(
              'Camera tilt corrected: ${cal.uprightDeg.abs().toStringAsFixed(1)}° · '
              'tracking confidence ${(cal.meanLikelihood * 100).round()}%',
              style: labelStyle.copyWith(letterSpacing: 0),
            ),
            const SizedBox(height: 6),
            const Text(
              'Recalibrate if you move the phone.',
              style: TextStyle(color: Scope.muted),
            ),
          ],
        ),
      ),
    );
  }
}
