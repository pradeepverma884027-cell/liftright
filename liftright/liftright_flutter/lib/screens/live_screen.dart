// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liftright_core/liftright_core.dart';

import '../pose/simulated_pose_source.dart';
import '../services/cue_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/scope_widgets.dart';
import '../widgets/skeleton_view.dart';
import 'summary_screen.dart';

/// F-03..F-05: camera view with skeleton, channel bars, cue banner, reps, Stop.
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
      context,
      MaterialPageRoute<void>(builder: (_) => SummaryScreen(summary: s)),
    );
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
    final side = c.pipeline.cal.view == CameraView.side;
    final src = app.source;
    final cueFresh =
        c.lastCueAt != null &&
        DateTime.now().difference(c.lastCueAt!).inMilliseconds < 2500;
    final tracking = f?.tracking ?? false;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _stop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            '${quiet ? 'Recording · quiet mode' : 'Live'} · ${side ? 'side' : 'front'} view',
          ),
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 340),
                  child: SkeletonView(
                    source: src,
                    pose: c.lastPose,
                    alert: cueFresh,
                    minLikelihood: cfg.minLikelihood,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (f != null && !tracking)
                const _Banner(
                  'Step back into view: LiftRight can\'t see your trunk.',
                  Scope.warn,
                ),
              if (cueFresh && c.lastCue != null)
                _Banner(
                  CueService.phrases[c.lastCue]!,
                  Scope.error,
                  key: const Key('live.cue'),
                ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: MetricTile(
                      label: 'Reps',
                      value: '${f?.repCount ?? 0}',
                      color: Scope.text,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: MetricTile(
                      label: 'Within thresholds',
                      value: c.reps.isEmpty
                          ? '—'
                          : '${(100 * c.reps.where((r) => r.withinThresholds).length / c.reps.length).round()}%',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ChannelBar(
                label: 'FORWARD BEND',
                unit: '°',
                value: f?.flexion ?? 0,
                threshold: cfg.flexionThresholdDeg,
                max: 90,
                active: f?.active[Channel.flexion] ?? false,
                enabled: cfg.flexionEnabled,
                color: Scope.flex,
              ),
              const SizedBox(height: 14),
              if (side) ...[
                ChannelBar(
                  label: 'KNEE BEND · LOW = STOOP',
                  unit: '°',
                  value: f?.kneeFlexion ?? 0,
                  threshold: cfg.stoopKneeDeg,
                  max: 120,
                  active: f?.active[Channel.stoop] ?? false,
                  enabled: cfg.stoopEnabled,
                  color: Scope.warn,
                ),
                const SizedBox(height: 14),
              ] else ...[
                ChannelBar(
                  label: 'SIDE BEND',
                  unit: '°',
                  value: f?.lateral ?? 0,
                  threshold: cfg.lateralThresholdDeg,
                  max: 35,
                  active: f?.active[Channel.lateral] ?? false,
                  enabled: cfg.asymmetryEnabled,
                  color: Scope.asym,
                ),
                const SizedBox(height: 14),
              ],
              ChannelBar(
                label: 'TWIST (APPROX.)',
                unit: '°',
                value: f?.twist ?? 0,
                threshold: cfg.twistThresholdDeg,
                max: 50,
                active: f?.active[Channel.twist] ?? false,
                enabled: cfg.asymmetryEnabled,
                color: Scope.asym,
              ),
              const SizedBox(height: 14),
              ChannelBar(
                label: 'BENDING SPEED',
                unit: '°/s',
                value: f?.speed ?? 0,
                threshold: cfg.speedThresholdDps,
                max: 240,
                active: f?.active[Channel.speed] ?? false,
                enabled: cfg.speedEnabled,
                color: Scope.speed,
              ),
              const SizedBox(height: 16),
              Container(
                height: 120,
                decoration: BoxDecoration(
                  border: Border.all(color: Scope.line),
                  color: Scope.bg,
                ),
                child: CustomPaint(
                  painter: ScopePainter(List.of(c.history), cfg),
                  size: Size.infinite,
                ),
              ),
              if (src is SimulatedPoseSource) ...[
                const SizedBox(height: 12),
                Text('DEMO LIFTER', style: labelStyle),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final s in SimScenario.values.where(
                      (s) => s != SimScenario.stand,
                    ))
                      ChoiceChip(
                        label: Text(s.name),
                        selected: src.scenario == s,
                        onSelected: (_) => setState(() => src.setScenario(s)),
                      ),
                  ],
                ),
              ],
              if (c.pipeline.dataQualityFlags.contains('view_changed')) ...[
                const SizedBox(height: 12),
                const Text(
                  'You seem to have turned, or the phone moved. Recalibrate after this session.',
                  style: TextStyle(color: Scope.warn),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                height: 72,
                child: FilledButton(
                  key: const Key('live.stop'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Scope.error,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _stopping ? null : _stop,
                  child: Text(
                    _stopping ? 'SAVING…' : 'STOP',
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  final String text;
  final Color color;
  const _Banner(this.text, this.color, {super.key});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 6),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.15),
      border: Border(left: BorderSide(color: color, width: 4)),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color),
    ),
  );
}
