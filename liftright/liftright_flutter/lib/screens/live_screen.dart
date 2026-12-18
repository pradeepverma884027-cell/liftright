// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liftright_core/liftright_core.dart';

import '../sensors/simulated_source.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/scope_widgets.dart';
import 'summary_screen.dart';

/// F-03..F-05: three channel bars, rep counter, scope trace, big Stop.
class LiveScreen extends StatefulWidget {
  const LiveScreen({super.key});
  @override
  State<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends State<LiveScreen> {
  SessionController? _c;
  bool _stopping = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c == null) {
      _c = SessionController(AppScope.of(context))..addListener(_tick);
      _c!.start();
    }
  }

  void _tick() => setState(() {});

  Future<void> _stop() async {
    if (_stopping) return;
    setState(() => _stopping = true);
    final s = await _c!.stop();
    if (!mounted) return;
    await Navigator.pushReplacement(
        context, MaterialPageRoute<void>(builder: (_) => SummaryScreen(summary: s)));
  }

  @override
  void dispose() {
    _c?.removeListener(_tick);
    if (_c?.running ?? false) _c!.stop();
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = _c!;
    final f = c.last;
    final cfg = app.config;
    final quiet = app.mode == SessionMode.quiet;
    final src = app.source;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _stop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(quiet ? 'Live · quiet mode' : 'Live'),
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Row(children: [
              Expanded(child: MetricTile(label: 'Reps', value: '${f?.repCount ?? 0}', color: Scope.text)),
              const SizedBox(width: 12),
              Expanded(
                  child: MetricTile(
                      label: 'Within thresholds',
                      value: c.reps.isEmpty
                          ? '—'
                          : '${(100 * c.reps.where((r) => r.withinThresholds).length / c.reps.length).round()}%')),
            ]),
            const SizedBox(height: 16),
            ChannelBar(
              label: 'CH1 FLEXION',
              unit: '°',
              value: f?.flexion ?? 0,
              threshold: cfg.flexionThresholdDeg,
              max: 70,
              active: f?.active[Channel.flexion] ?? false,
              enabled: cfg.flexionEnabled,
              color: Scope.flex,
            ),
            const SizedBox(height: 14),
            ChannelBar(
              label: 'CH2 TWIST',
              unit: '°',
              value: f?.twist ?? 0,
              threshold: cfg.twistThresholdDeg,
              max: 45,
              active: f?.active[Channel.twist] ?? false,
              enabled: cfg.asymmetryEnabled,
              color: Scope.asym,
            ),
            const SizedBox(height: 14),
            ChannelBar(
              label: 'CH2 SIDE BEND',
              unit: '°',
              value: f?.lateral ?? 0,
              threshold: cfg.lateralThresholdDeg,
              max: 30,
              active: f?.active[Channel.lateral] ?? false,
              enabled: cfg.asymmetryEnabled,
              color: Scope.asym,
            ),
            const SizedBox(height: 14),
            ChannelBar(
              label: 'CH3 SPEED',
              unit: '°/s',
              value: f?.speed ?? 0,
              threshold: cfg.speedThresholdDps,
              max: 200,
              active: f?.active[Channel.speed] ?? false,
              enabled: cfg.speedEnabled,
              color: Scope.speed,
            ),
            const SizedBox(height: 16),
            Container(
              height: 160,
              decoration: BoxDecoration(border: Border.all(color: Scope.line), color: Scope.bg),
              child: CustomPaint(painter: ScopePainter(List.of(c.history), cfg), size: Size.infinite),
            ),
            if (src is SimulatedSource) ...[
              const SizedBox(height: 12),
              Text('SIMULATED WEARER', style: labelStyle),
              Wrap(spacing: 6, children: [
                for (final s in [SimScenario.hinge, SimScenario.stoop, SimScenario.twist, SimScenario.fast, SimScenario.mixed])
                  ChoiceChip(
                    label: Text(s.name),
                    selected: src.scenario == s,
                    onSelected: (_) => setState(() => src.setScenario(s)),
                  ),
              ]),
            ],
            if (c.pipeline.slipSuspected) ...[
              const SizedBox(height: 12),
              const Text('A sensor may have moved. Recalibrate after this session.',
                  style: TextStyle(color: Scope.warn)),
            ],
            const SizedBox(height: 20),
            SizedBox(
              height: 72,
              child: FilledButton(
                key: const Key('live.stop'),
                style: FilledButton.styleFrom(backgroundColor: Scope.error, foregroundColor: Colors.white),
                onPressed: _stopping ? null : _stop,
                child: Text(_stopping ? 'SAVING…' : 'STOP', style: const TextStyle(fontSize: 22)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
