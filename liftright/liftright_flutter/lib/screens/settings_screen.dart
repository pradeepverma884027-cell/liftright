// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liftright_core/liftright_core.dart';

import '../services/feedback_service.dart';
import '../services/report_pdf.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/scope_widgets.dart';
import 'account_screen.dart';

/// S-01..S-05.
class SettingsScreen extends StatelessWidget {
  final bool backendAvailable;
  const SettingsScreen({super.key, this.backendAvailable = true});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final c = app.config;
    Widget threshold(String label, String unit, double value, (double, double) range, bool enabled,
            ValueChanged<double> onChanged, ValueChanged<bool> onToggle, {String? note}) =>
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 8, 4),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(label, style: monoStyle.copyWith(fontWeight: FontWeight.w700)),
                const Spacer(),
                Text('${value.round()}$unit', style: monoStyle.copyWith(color: Scope.accent)),
                Switch(value: enabled, onChanged: onToggle),
              ]),
              Slider(
                value: value,
                min: range.$1,
                max: range.$2,
                divisions: (range.$2 - range.$1).round(),
                onChanged: enabled ? onChanged : null,
              ),
              if (note != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(note, style: labelStyle.copyWith(letterSpacing: 0))),
            ]),
          ),
        );
    return ListView(padding: const EdgeInsets.all(16), children: [
      const SectionHeader('S-01', 'Thresholds'),
      threshold('CH1 Flexion', '°', c.flexionThresholdDeg, PipelineConfig.flexionRange, c.flexionEnabled,
          (v) => app.updateThresholds(flexion: v), (b) => app.updateThresholds(flexionEnabled: b),
          note: 'Lower-back bend (upper sensor minus belt sensor). Coaching cue, not an injury limit.'),
      const SizedBox(height: 8),
      threshold('CH2 Twist', '°', c.twistThresholdDeg, PipelineConfig.twistRange, c.asymmetryEnabled,
          (v) => app.updateThresholds(twist: v), (b) => app.updateThresholds(asymmetryEnabled: b),
          note: 'Measured to about ±5°, so values under 10° are not offered.'),
      const SizedBox(height: 8),
      threshold('CH2 Side bend', '°', c.lateralThresholdDeg, PipelineConfig.lateralRange, c.asymmetryEnabled,
          (v) => app.updateThresholds(lateral: v), (b) => app.updateThresholds(asymmetryEnabled: b)),
      const SizedBox(height: 8),
      threshold('CH3 Speed', '°/s', c.speedThresholdDps, PipelineConfig.speedRange, c.speedEnabled,
          (v) => app.updateThresholds(speed: v), (b) => app.updateThresholds(speedEnabled: b),
          note: 'Provisional default. A quiet-mode baseline week is the best way to set it.'),
      TextButton(
        onPressed: () => app.updateThresholds(flexion: 30, twist: 15, lateral: 10, speed: 90),
        child: const Text('Reset to PRD defaults'),
      ),
      const SectionHeader('S-02 / S-03', 'Feedback'),
      SegmentedButton<FeedbackMode>(
        segments: const [
          ButtonSegment(value: FeedbackMode.haptic, label: Text('Vibrate')),
          ButtonSegment(value: FeedbackMode.audio, label: Text('Sound')),
          ButtonSegment(value: FeedbackMode.both, label: Text('Both')),
        ],
        selected: {app.feedback.mode},
        onSelectionChanged: (s) => app.setFeedback(s.first),
      ),
      const SizedBox(height: 8),
      Text('Vibration strength', style: labelStyle),
      Slider(
        value: app.feedback.intensity.toDouble(),
        min: 50,
        max: 255,
        onChanged: (v) => app.setFeedback(app.feedback.mode, intensity: v.round()),
      ),
      SwitchListTile(
        title: const Text('Quiet mode'),
        subtitle: const Text('Record without cues. Use it for a baseline week.'),
        value: app.mode == SessionMode.quiet,
        onChanged: (q) => app.setMode(q ? SessionMode.quiet : SessionMode.feedback),
      ),
      const SectionHeader('SENSORS', 'Source'),
      SwitchListTile(
        key: const Key('settings.simulator'),
        title: const Text('Use simulator'),
        subtitle: const Text('Synthetic sensors for demos. Turn off to pair real Bluetooth sensors.'),
        value: app.useSimulator,
        onChanged: (v) => app.switchSource(simulator: v),
      ),
      const SectionHeader('S-04', 'Your data'),
      ListTile(
        title: const Text('Keep sessions for'),
        trailing: DropdownButton<int>(
          value: app.store.retentionDays,
          items: [for (final d in [30, 90, 180, 365]) DropdownMenuItem(value: d, child: Text('$d days'))],
          onChanged: (d) async {
            await app.setRetentionDays(d!);
          },
        ),
      ),
      ListTile(
        leading: const Icon(Icons.ios_share),
        title: const Text('Export my data (JSON)'),
        onTap: () => shareJson(app.store.exportJson(), 'liftright-export.json'),
      ),
      ListTile(
        leading: const Icon(Icons.delete_forever, color: Scope.error),
        title: const Text('Delete all data on this phone'),
        onTap: () async {
          final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                    title: const Text('Delete everything?'),
                    content: const Text('Sessions, calibration and settings on this phone are deleted. '
                        'Use Account to delete server copies too.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
                    ],
                  ));
          if (ok ?? false) await app.wipeLocal();
        },
      ),
      if (backendAvailable) ...[
        const SectionHeader('ACCOUNT', 'Sync, sharing and team (optional)'),
        ListTile(
          leading: const Icon(Icons.cloud_outlined),
          title: const Text('Account, sharing and team'),
          subtitle: Text('${app.store.queue.length} sessions waiting to sync'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const AccountScreen())),
        ),
      ],
      const SizedBox(height: 16),
      const BoundaryNote(),
      const SizedBox(height: 24),
    ]);
  }
}
