import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liftright_core/liftright_core.dart';

import '../sensors/sensor_source.dart';
import '../sensors/simulated_source.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/scope_widgets.dart';

enum _Step { ready, still, bend, done, failed }

/// F-02: 3 s still stance, then a slow forward bend, with quality gates.
class CalibrateScreen extends StatefulWidget {
  const CalibrateScreen({super.key});
  @override
  State<CalibrateScreen> createState() => _CalibrateScreenState();
}

class _CalibrateScreenState extends State<CalibrateScreen> {
  static const stillSamples = 300, bendSamples = 250;
  _Step _step = _Step.ready;
  final _still = <SamplePair>[], _bend = <SamplePair>[];
  StreamSubscription<SamplePair>? _sub;
  PairCalibration? _result;

  Future<void> _start() async {
    final src = AppScope.of(context).source;
    _still.clear();
    _bend.clear();
    if (src is SimulatedSource) src.setScenario(SimScenario.stand);
    setState(() => _step = _Step.still);
    _sub = src.samples.listen(_onSample);
    await src.startStreaming();
  }

  void _onSample(SamplePair p) {
    final src = AppScope.of(context).source;
    if (_step == _Step.still) {
      _still.add(p);
      if (_still.length >= stillSamples) {
        if (src is SimulatedSource) src.setScenario(SimScenario.calibrationBend);
        _step = _Step.bend;
      }
    } else if (_step == _Step.bend) {
      _bend.add(p);
      if (_bend.length >= bendSamples) _finish();
    }
    if ((_still.length + _bend.length) % 10 == 0) setState(() {});
  }

  Future<void> _finish() async {
    final app = AppScope.of(context);
    await _sub?.cancel();
    await app.source.stopStreaming();
    final src = app.source;
    if (src is SimulatedSource) src.setScenario(SimScenario.stand);
    // Skip the first and last 0.2 s of the bend, as in the core tests.
    final bend = _bend.sublist(20, _bend.length - 20);
    try {
      final cal = PairCalibration(
        SensorCalibration.fromRecording([for (final s in _still) s.$1], [for (final s in bend) s.$1]),
        SensorCalibration.fromRecording([for (final s in _still) s.$2], [for (final s in bend) s.$2]),
      );
      _result = cal;
      if (cal.ok && cal.thorax.quality.headingResolved && cal.pelvis.quality.headingResolved) {
        await app.saveCalibration(cal);
        setState(() => _step = _Step.done);
      } else {
        setState(() => _step = _Step.failed);
      }
    } catch (_) {
      setState(() => _step = _Step.failed);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = switch (_step) {
      _Step.still => _still.length / stillSamples,
      _Step.bend => _bend.length / bendSamples,
      _ => _step == _Step.done ? 1.0 : 0.0,
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Calibrate')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const SectionHeader('WHY', 'Zero the sensors on your body'),
        const Text('Calibration removes gyro bias and how each sensor sits on you. '
            'Redo it whenever you re-clip a sensor.'),
        const SizedBox(height: 16),
        _StepCard(
          n: 1,
          title: 'Stand tall and still for 3 s',
          active: _step == _Step.still,
          done: _step.index > _Step.still.index && _step != _Step.failed,
        ),
        _StepCard(
          n: 2,
          title: 'Slowly bend forward, hands toward knees',
          active: _step == _Step.bend,
          done: _step == _Step.done,
        ),
        const SizedBox(height: 16),
        LinearProgressIndicator(value: progress, color: Scope.accent, backgroundColor: Scope.surface2),
        const SizedBox(height: 16),
        if (_step == _Step.ready || _step == _Step.failed)
          FilledButton(key: const Key('cal.start'), onPressed: _start, child: Text(_step == _Step.failed ? 'RETRY' : 'START')),
        if (_step == _Step.failed && _result != null) _Quality(_result!, failed: true),
        if (_step == _Step.done && _result != null) ...[
          _Quality(_result!),
          const SizedBox(height: 12),
          FilledButton(key: const Key('cal.done'), onPressed: () => Navigator.pop(context, true), child: const Text('DONE')),
        ],
      ]),
    );
  }
}

class _StepCard extends StatelessWidget {
  final int n;
  final String title;
  final bool active, done;
  const _StepCard({required this.n, required this.title, required this.active, required this.done});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Card(
          shape: RoundedRectangleBorder(
              side: BorderSide(color: active ? Scope.accent : Scope.line),
              borderRadius: BorderRadius.circular(6)),
          child: ListTile(
            leading: Text('0$n', style: monoStyle.copyWith(color: Scope.accent, fontWeight: FontWeight.w700)),
            title: Text(title),
            trailing: done ? const Icon(Icons.check, color: Scope.accent) : null,
          ),
        ),
      );
}

class _Quality extends StatelessWidget {
  final PairCalibration cal;
  final bool failed;
  const _Quality(this.cal, {this.failed = false});
  @override
  Widget build(BuildContext context) {
    String row(String n, SensorCalibration c) =>
        '$n  accel err ${(c.quality.accelMagnitudeError * 100).toStringAsFixed(1)}% · '
        'gyro noise ${c.quality.gyroNoiseDps.toStringAsFixed(2)}°/s · '
        'tilt ${c.quality.mountTiltDeg.toStringAsFixed(0)}° · heading ${c.quality.headingResolved ? '✓' : '✗'}';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(failed ? 'Calibration failed: keep still in step 1 and bend slowly in step 2.' : 'Calibration OK',
              style: TextStyle(color: failed ? Scope.error : Scope.accent, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(row('UPPER', cal.thorax), style: labelStyle.copyWith(letterSpacing: 0)),
          Text(row('LOWER', cal.pelvis), style: labelStyle.copyWith(letterSpacing: 0)),
        ]),
      ),
    );
  }
}
