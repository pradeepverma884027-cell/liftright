// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liftright_core/liftright_core.dart';

import '../services/cue_service.dart';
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
    Widget threshold(
      String label,
      String unit,
      double value,
      (double, double) range,
      bool enabled,
      ValueChanged<double> onChanged,
      ValueChanged<bool> onToggle, {
      String? note,
    }) => Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  label,
                  style: monoStyle.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                Text(
                  '${value.round()}$unit',
                  style: monoStyle.copyWith(color: Scope.accent),
                ),
                Switch(value: enabled, onChanged: onToggle),
              ],
            ),
            Slider(
              value: value,
              min: range.$1,
              max: range.$2,
              divisions: (range.$2 - range.$1).round(),
              onChanged: enabled ? onChanged : null,
            ),
            if (note != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(note, style: labelStyle.copyWith(letterSpacing: 0)),
              ),
          ],
        ),
      ),
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader('S-01', 'Thresholds'),
        threshold(
          'Forward bend',
          '°',
          c.flexionThresholdDeg,
          PipelineConfig.flexionRange,
          c.flexionEnabled,
          (v) => app.updateThresholds(flexion: v),
          (b) => app.updateThresholds(flexionEnabled: b),
          note:
              'Trunk angle from upright (hip to shoulder line). Includes bending at the hips. Coaching cue, not an injury limit.',
        ),
        const SizedBox(height: 8),
        threshold(
          'Twist',
          '°',
          c.twistThresholdDeg,
          PipelineConfig.twistRange,
          c.asymmetryEnabled,
          (v) => app.updateThresholds(twist: v),
          (b) => app.updateThresholds(asymmetryEnabled: b),
          note:
              'Approximate: it relies on the pose model\'s depth estimate. Values under 10° are not offered.',
        ),
        const SizedBox(height: 8),
        threshold(
          'Side bend',
          '°',
          c.lateralThresholdDeg,
          PipelineConfig.lateralRange,
          c.asymmetryEnabled,
          (v) => app.updateThresholds(lateral: v),
          (b) => app.updateThresholds(asymmetryEnabled: b),
          note: 'Front view only.',
        ),
        const SizedBox(height: 8),
        threshold(
          'Bending speed',
          '°/s',
          c.speedThresholdDps,
          PipelineConfig.speedRange,
          c.speedEnabled,
          (v) => app.updateThresholds(speed: v),
          (b) => app.updateThresholds(speedEnabled: b),
          note:
              'Provisional default. A quiet-mode baseline week is the best way to set it.',
        ),
        SwitchListTile(
          title: const Text('Stooping cue'),
          subtitle: Text(
            'Side view only: forward bend past ${c.stoopTrunkDeg.round()}° with knees nearly straight.',
          ),
          value: c.stoopEnabled,
          onChanged: (b) => app.updateThresholds(stoopEnabled: b),
        ),
        TextButton(
          onPressed: () => app.updateThresholds(
            flexion: 45,
            twist: 20,
            lateral: 12,
            speed: 90,
          ),
          child: const Text('Reset to defaults'),
        ),
        const SectionHeader('S-02 / S-03', 'Cues'),
        SegmentedButton<CueMode>(
          segments: const [
            ButtonSegment(value: CueMode.voice, label: Text('Spoken')),
            ButtonSegment(value: CueMode.tone, label: Text('Tones')),
          ],
          selected: {app.cues.mode},
          onSelectionChanged: (s) => app.setCueMode(s.first),
        ),
        SwitchListTile(
          title: const Text('Quiet mode'),
          subtitle: const Text(
            'Record without cues. Use it for a baseline week.',
          ),
          value: app.mode == SessionMode.quiet,
          onChanged: (q) =>
              app.setMode(q ? SessionMode.quiet : SessionMode.feedback),
        ),
        const SectionHeader('CAMERA', 'Source'),
        SwitchListTile(
          key: const Key('settings.demo'),
          title: const Text('Demo lifter'),
          subtitle: Text(
            app.cameraAvailable
                ? 'Use a simulated lifter instead of the camera, for demos.'
                : 'This device has no supported camera, so the demo lifter is used.',
          ),
          value: app.usingDemo,
          onChanged: app.cameraAvailable ? (v) => app.useSource(demo: v) : null,
        ),
        if (!app.usingDemo)
          SwitchListTile(
            title: const Text('Use front camera'),
            subtitle: const Text(
              'Back camera is usually sharper. Changing camera needs a new calibration.',
            ),
            value: app.frontCamera,
            onChanged: (v) => app.useSource(demo: false, front: v),
          ),
        const SectionHeader('S-04', 'Your data'),
        ListTile(
          title: const Text('Keep sessions for'),
          trailing: DropdownButton<int>(
            value: app.store.retentionDays,
            items: [
              for (final d in [30, 90, 180, 365])
                DropdownMenuItem(value: d, child: Text('$d days')),
            ],
            onChanged: (d) async {
              await app.setRetentionDays(d!);
            },
          ),
        ),
        ListTile(
          leading: const Icon(Icons.ios_share),
          title: const Text('Export my data (JSON)'),
          onTap: () =>
              shareJson(app.store.exportJson(), 'liftright-export.json'),
        ),
        ListTile(
          leading: const Icon(Icons.delete_forever, color: Scope.error),
          title: const Text('Delete all data on this phone'),
          onTap: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Delete everything?'),
                content: const Text(
                  'Sessions, calibration and settings on this phone are deleted. '
                  'Use Account to delete server copies too.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            );
            if (ok ?? false) await app.wipeLocal();
          },
        ),
        if (backendAvailable) ...[
          const SectionHeader('ACCOUNT', 'Sync, sharing and team (optional)'),
          ListTile(
            leading: const Icon(Icons.cloud_outlined),
            title: const Text('Account, sharing and team'),
            subtitle: Text(
              '${app.store.queue.length} sessions waiting to sync',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const AccountScreen()),
            ),
          ),
        ],
        const SizedBox(height: 16),
        const BoundaryNote(),
        const SizedBox(height: 24),
      ],
    );
  }
}
