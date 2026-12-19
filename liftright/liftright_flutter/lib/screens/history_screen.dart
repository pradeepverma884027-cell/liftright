// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liftright_core/liftright_core.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/scope_widgets.dart';
import 'summary_screen.dart';

/// R-03: trend against the user's own baseline, never against other people.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final sessions = app.sessions;
    if (sessions.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No sessions yet. Start one from the Session tab.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Scope.muted),
          ),
        ),
      );
    }
    final withReps = sessions.where((s) => s.repCount > 0).toList();
    final chrono = withReps.reversed.toList();
    final baseline = chrono.take(3).toList();
    final recent = chrono.length > 3
        ? chrono.skip(chrono.length - 3).toList()
        : <SessionSummary>[];
    double avg(List<SessionSummary> l) => l.isEmpty
        ? 0
        : l.map((s) => s.percentWithin).reduce((a, b) => a + b) / l.length;
    final queued = app.store.queue.toSet();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader('TREND', '% of reps within thresholds'),
        SizedBox(
          height: 110,
          child: CustomPaint(painter: _Trend(chrono), size: Size.infinite),
        ),
        const SizedBox(height: 8),
        if (recent.isNotEmpty)
          Text(
            'Your first 3 sessions: ${avg(baseline).round()}% · last 3: ${avg(recent).round()}% '
            '(${(avg(recent) - avg(baseline)) >= 0 ? '+' : ''}${(avg(recent) - avg(baseline)).round()} pts vs your own baseline)',
            style: labelStyle.copyWith(letterSpacing: 0),
          )
        else
          Text(
            'A trend appears after 4 sessions with reps.',
            style: labelStyle.copyWith(letterSpacing: 0),
          ),
        const SectionHeader('SESSIONS', 'Most recent first'),
        for (final s in sessions)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: ListTile(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => SummaryScreen(summary: s),
                  ),
                ),
                title: Text(
                  '${s.repCount} reps · ${s.percentWithin.round()}% within',
                  style: monoStyle,
                ),
                subtitle: Text(
                  '${s.startedAt.toLocal().toString().substring(0, 16)} · ${s.mode.name}'
                  '${queued.contains(s.id) ? ' · not synced' : ''}',
                  style: labelStyle.copyWith(letterSpacing: 0),
                ),
                trailing: Wrap(
                  spacing: 4,
                  children: [
                    for (final c in [
                      Channel.flexion,
                      Channel.twist,
                      Channel.lateral,
                      Channel.speed,
                    ])
                      if (s.flagged(c) > 0)
                        Chip(
                          label: Text('${s.flagged(c)}'),
                          visualDensity: VisualDensity.compact,
                          side: BorderSide(color: channelColor(c)),
                        ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Trend extends CustomPainter {
  final List<SessionSummary> s;
  _Trend(this.s);
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()..color = Scope.line;
    for (final v in [0, 50, 100]) {
      final y = size.height - v / 100 * size.height;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    if (s.isEmpty) return;
    final p = Path();
    for (var i = 0; i < s.length; i++) {
      final x = s.length == 1
          ? size.width / 2
          : size.width * i / (s.length - 1);
      final y = size.height - s[i].percentWithin / 100 * size.height;
      i == 0 ? p.moveTo(x, y) : p.lineTo(x, y);
      canvas.drawCircle(Offset(x, y), 3, Paint()..color = Scope.accent);
    }
    canvas.drawPath(
      p,
      Paint()
        ..color = Scope.accent
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
