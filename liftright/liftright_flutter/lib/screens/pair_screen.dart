import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../sensors/sensor_source.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/scope_widgets.dart';

/// F-01: scan, assign thorax/pelvis roles, confirm with tap-to-identify.
class PairScreen extends StatefulWidget {
  const PairScreen({super.key});
  @override
  State<PairScreen> createState() => _PairScreenState();
}

class _PairScreenState extends State<PairScreen> {
  List<SensorInfo> _found = [];
  SensorInfo? _thorax, _pelvis;
  StreamSubscription<List<SensorInfo>>? _sub;
  String? _error;
  bool _busy = false;
  bool _confirmedT = false, _confirmedP = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sub == null) _scan();
  }

  Future<void> _scan() async {
    final src = AppScope.of(context).source;
    await _sub?.cancel();
    _sub = src.discovered.listen((l) => setState(() => _found = l));
    setState(() => _error = null);
    try {
      await src.startScan();
    } catch (e) {
      setState(() => _error = '$e');
    }
  }

  Future<void> _connect() async {
    final app = AppScope.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await app.source.connect(thorax: _thorax!, pelvis: _pelvis!);
      if (mounted) setState(() {});
    } catch (e) {
      setState(() => _error = 'Could not connect: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final connected = app.source.currentState == SourceState.connected ||
        app.source.currentState == SourceState.streaming;
    return Scaffold(
      appBar: AppBar(title: const Text('Pair sensors')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('Source: ${app.source.label}', style: labelStyle),
        const SectionHeader('STEP 1', 'Clip sensors on'),
        const Text('Upper sensor: centre of the upper back, between the shoulder blades (T8).\n'
            'Lower sensor: on the belt over the base of the spine (sacrum).'),
        const SectionHeader('STEP 2', 'Assign roles'),
        if (_found.isEmpty)
          const Padding(padding: EdgeInsets.all(12), child: Text('Scanning… keep sensors close to the phone.')),
        for (final s in _found)
          Card(
            child: ListTile(
              title: Text(s.name, style: monoStyle),
              subtitle: Text('${s.id}${s.rssi != null ? ' · ${s.rssi} dBm' : ''}', style: labelStyle),
              trailing: SegmentedButton<SensorRole?>(
                segments: const [
                  ButtonSegment(value: SensorRole.thorax, label: Text('Upper')),
                  ButtonSegment(value: SensorRole.pelvis, label: Text('Lower')),
                ],
                emptySelectionAllowed: true,
                selected: {
                  if (_thorax?.id == s.id) SensorRole.thorax,
                  if (_pelvis?.id == s.id) SensorRole.pelvis,
                },
                onSelectionChanged: connected
                    ? null
                    : (sel) => setState(() {
                          final r = sel.isEmpty ? null : sel.first;
                          if (_thorax?.id == s.id) _thorax = null;
                          if (_pelvis?.id == s.id) _pelvis = null;
                          if (r == SensorRole.thorax) _thorax = s;
                          if (r == SensorRole.pelvis) _pelvis = s;
                        }),
              ),
            ),
          ),
        const SizedBox(height: 12),
        if (!connected)
          FilledButton(
            key: const Key('pair.connect'),
            onPressed: _thorax != null && _pelvis != null && !_busy ? _connect : null,
            child: Text(_busy ? 'CONNECTING…' : 'CONNECT'),
          ),
        if (connected) ...[
          const SectionHeader('STEP 3', 'Confirm which is which'),
          const Text('Tap Identify: the sensor blinks and buzzes. Check it is on the body part shown.'),
          const SizedBox(height: 8),
          for (final (role, label) in [(SensorRole.thorax, 'Upper back'), (SensorRole.pelvis, 'Belt')])
            CheckboxListTile(
              value: role == SensorRole.thorax ? _confirmedT : _confirmedP,
              onChanged: (v) => setState(() => role == SensorRole.thorax ? _confirmedT = v! : _confirmedP = v!),
              title: Text(label),
              secondary: OutlinedButton(onPressed: () => app.source.identify(role), child: const Text('IDENTIFY')),
            ),
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('pair.done'),
            onPressed: _confirmedT && _confirmedP ? () => Navigator.pop(context, true) : null,
            child: const Text('DONE'),
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!, style: const TextStyle(color: Scope.error)),
          TextButton(onPressed: _scan, child: const Text('Scan again')),
        ],
      ]),
    );
  }
}
