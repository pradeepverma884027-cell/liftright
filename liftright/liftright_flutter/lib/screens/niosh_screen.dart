// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liftright_core/liftright_core.dart';

import '../theme.dart';
import '../widgets/scope_widgets.dart';

/// R-04: optional NIOSH RLE estimate. Load and geometry are user-entered;
/// asymmetry defaults to the measured peak twist (G11).
class NioshScreen extends StatefulWidget {
  final double measuredTwistDeg;
  const NioshScreen({super.key, this.measuredTwistDeg = 0});
  @override
  State<NioshScreen> createState() => _NioshScreenState();
}

class _NioshScreenState extends State<NioshScreen> {
  late double h = 40,
      v = 30,
      d = 70,
      a = widget.measuredTwistDeg.roundToDouble(),
      load = 15;

  @override
  Widget build(BuildContext context) {
    final r = nioshRwl(hCm: h, vCm: v, dCm: d, asymmetryDeg: a, loadKg: load);
    Widget slider(
      String label,
      String unit,
      double value,
      double min,
      double max,
      ValueChanged<double> on,
    ) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: ${value.round()} $unit',
          style: labelStyle.copyWith(letterSpacing: 0),
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: (max - min).round(),
          onChanged: on,
        ),
      ],
    );
    return Scaffold(
      appBar: AppBar(title: const Text('NIOSH estimate')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'The NIOSH Revised Lifting Equation needs the load weight, which a camera cannot '
            'measure. Enter it with the lift geometry. Asymmetry starts at your measured peak twist.',
          ),
          const SizedBox(height: 12),
          slider('Load', 'kg', load, 1, 50, (x) => setState(() => load = x)),
          slider(
            'Horizontal distance H (hands to ankles)',
            'cm',
            h,
            25,
            63,
            (x) => setState(() => h = x),
          ),
          slider(
            'Vertical height V (hands at start)',
            'cm',
            v,
            0,
            175,
            (x) => setState(() => v = x),
          ),
          slider(
            'Travel distance D',
            'cm',
            d,
            25,
            175,
            (x) => setState(() => d = x),
          ),
          slider(
            'Asymmetry angle A',
            '°',
            a,
            0,
            135,
            (x) => setState(() => a = x),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  label: 'RWL',
                  value: '${r.rwl.toStringAsFixed(1)} kg',
                  sub: 'recommended weight limit',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricTile(
                  label: 'Lifting index',
                  value: r.liftingIndex!.toStringAsFixed(2),
                  color: r.liftingIndex! > 1 ? Scope.warn : Scope.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(r.label),
          const SizedBox(height: 8),
          Text(
            'HM ${r.hm.toStringAsFixed(2)} · VM ${r.vm.toStringAsFixed(2)} · DM ${r.dm.toStringAsFixed(2)} · '
            'AM ${r.am.toStringAsFixed(2)} · FM 1 · CM 1',
            style: labelStyle.copyWith(letterSpacing: 0),
          ),
          const SizedBox(height: 16),
          const Text(
            'Frequency and coupling multipliers are set to 1 (occasional lifts, good grip). '
            'This is an estimate for discussion, not an assessment.',
            style: TextStyle(color: Scope.muted),
          ),
        ],
      ),
    );
  }
}
