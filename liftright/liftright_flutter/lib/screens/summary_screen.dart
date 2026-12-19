// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liftright_core/liftright_core.dart';

import '../services/report_pdf.dart';
import '../theme.dart';
import '../widgets/scope_widgets.dart';
import 'niosh_screen.dart';

/// R-01, R-02, R-04, R-05.
class SummaryScreen extends StatelessWidget {
  final SessionSummary summary;
  const SummaryScreen({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final ex = s.exposureSec;
    final total =
        (ex['neutral'] ?? 0) + (ex['moderate'] ?? 0) + (ex['awkward'] ?? 0);
    String pct(double? v) =>
        total == 0 ? '0%' : '${(100 * (v ?? 0) / total).round()}%';
    final dur = s.endedAt.difference(s.startedAt);
    final maxTwist = s.reps.isEmpty
        ? 0.0
        : s.reps.map((r) => r.peak.twist).reduce((a, b) => a > b ? a : b);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Session summary'),
        actions: [
          IconButton(
            tooltip: 'Export PDF',
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () => shareSessionPdf(s),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${_date(s.startedAt)} · ${dur.inMinutes} min ${dur.inSeconds % 60} s · ${s.mode.name} mode · ${s.view.name} view',
            style: labelStyle,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  label: 'Reps',
                  value: '${s.repCount}',
                  color: Scope.text,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricTile(
                  label: 'Within thresholds',
                  value: '${s.percentWithin.round()}%',
                  sub: 'of reps',
                ),
              ),
            ],
          ),
          const SectionHeader('CHANNELS', 'Reps over each threshold'),
          Row(
            children: [
              for (final c in _channels(s.view)) ...[
                Expanded(
                  child: MetricTile(
                    label: channelLabel(c),
                    value: '${s.flagged(c)}',
                    color: channelColor(c),
                  ),
                ),
                if (c != Channel.speed) const SizedBox(width: 6),
              ],
            ],
          ),
          const SectionHeader('EXPOSURE', 'Time in ISO 11226 trunk bands'),
          _BandBar(
            neutral: ex['neutral'] ?? 0,
            moderate: ex['moderate'] ?? 0,
            awkward: ex['awkward'] ?? 0,
          ),
          const SizedBox(height: 6),
          Text(
            'Neutral 0–20° ${pct(ex['neutral'])} · Moderate 20–60° ${pct(ex['moderate'])} · '
            'Awkward >60° ${pct(ex['awkward'])}',
            style: labelStyle.copyWith(letterSpacing: 0),
          ),
          if (s.dataQualityFlags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Data quality: ${s.dataQualityFlags.map(_flagText).join('; ')}',
              style: const TextStyle(color: Scope.warn),
            ),
          ],
          const SectionHeader('PER REP', 'Peak forward bend by rep'),
          SizedBox(
            height: 90,
            child: CustomPaint(
              painter: _RepSpark(
                s.reps,
                (s.thresholds['flexion'] as num).toDouble(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _RepTable(s.reps),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.calculate_outlined),
            label: const Text('NIOSH LIFTING INDEX ESTIMATE'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => NioshScreen(measuredTwistDeg: maxTwist),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const BoundaryNote(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  /// Side view can't see side bend; front view can't see knee bend (stoop).
  static List<Channel> _channels(CameraView v) => v == CameraView.side
      ? [Channel.flexion, Channel.stoop, Channel.twist, Channel.speed]
      : [Channel.flexion, Channel.lateral, Channel.twist, Channel.speed];

  static String _flagText(String f) => switch (f) {
    'tracking_lost' => 'you were out of view for more than 10% of the session',
    'rep_dropped_tracking' => 'a rep was skipped because you left the view',
    'view_changed' => 'the phone moved or you turned; recalibrate',
    _ => f,
  };

  static String _date(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} '
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

class _BandBar extends StatelessWidget {
  final double neutral, moderate, awkward;
  const _BandBar({
    required this.neutral,
    required this.moderate,
    required this.awkward,
  });
  @override
  Widget build(BuildContext context) {
    final t = neutral + moderate + awkward;
    int f(double v) => t == 0 ? 1 : (1000 * v / t).round().clamp(0, 1000);
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        height: 16,
        child: Row(
          children: [
            Expanded(
              flex: f(neutral),
              child: Container(color: Scope.rep),
            ),
            Expanded(
              flex: f(moderate),
              child: Container(color: Scope.speed),
            ),
            Expanded(
              flex: f(awkward),
              child: Container(color: Scope.flex),
            ),
          ],
        ),
      ),
    );
  }
}

class _RepSpark extends CustomPainter {
  final List<RepEvent> reps;
  final double threshold;
  _RepSpark(this.reps, this.threshold);
  @override
  void paint(Canvas canvas, Size size) {
    const maxV = 90.0;
    double y(double v) => size.height - v.clamp(0, maxV) / maxV * size.height;
    final th = Paint()
      ..color = Scope.accent
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, y(threshold)), Offset(x + 4, y(threshold)), th);
    }
    if (reps.isEmpty) return;
    final w = size.width / reps.length;
    for (var i = 0; i < reps.length; i++) {
      final r = reps[i];
      canvas.drawRect(
        Rect.fromLTRB(
          i * w + w * 0.15,
          y(r.peak.flexion),
          (i + 1) * w - w * 0.15,
          size.height,
        ),
        Paint()
          ..color = r.flags.contains(Channel.flexion)
              ? Scope.error
              : Scope.flex.withValues(alpha: 0.7),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RepTable extends StatelessWidget {
  final List<RepEvent> reps;
  const _RepTable(this.reps);
  @override
  Widget build(BuildContext context) {
    if (reps.isEmpty) {
      return const Text(
        'No reps detected.',
        style: TextStyle(color: Scope.muted),
      );
    }
    const h = TextStyle(
      fontFamily: Scope.mono,
      fontSize: 12,
      color: Scope.muted,
    );
    const d = TextStyle(fontFamily: Scope.mono, fontSize: 12);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingTextStyle: h,
        dataTextStyle: d,
        columnSpacing: 18,
        headingRowHeight: 32,
        dataRowMinHeight: 28,
        dataRowMaxHeight: 32,
        columns: const [
          DataColumn(label: Text('#')),
          DataColumn(label: Text('FLEX°'), numeric: true),
          DataColumn(label: Text('TWIST°'), numeric: true),
          DataColumn(label: Text('SIDE°'), numeric: true),
          DataColumn(label: Text('KNEE°'), numeric: true),
          DataColumn(label: Text('°/s'), numeric: true),
          DataColumn(label: Text('FLAGS')),
        ],
        rows: [
          for (final r in reps)
            DataRow(
              cells: [
                DataCell(Text('${r.index}')),
                DataCell(Text(r.peak.flexion.toStringAsFixed(0))),
                DataCell(Text(r.peak.twist.toStringAsFixed(0))),
                DataCell(Text(r.peak.lateral?.toStringAsFixed(0) ?? '—')),
                DataCell(Text(r.peak.kneeFlexion?.toStringAsFixed(0) ?? '—')),
                DataCell(Text(r.peak.speed.toStringAsFixed(0))),
                DataCell(
                  Text(
                    r.flags.isEmpty
                        ? 'within'
                        : r.flags.map((f) => f.name).join(','),
                    style: d.copyWith(
                      color: r.flags.isEmpty ? Scope.muted : Scope.error,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
