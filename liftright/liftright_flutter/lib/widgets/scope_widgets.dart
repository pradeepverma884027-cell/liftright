// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liftright_core/liftright_core.dart';

import '../theme.dart';

Color channelColor(Channel c) => switch (c) {
  Channel.flexion => Scope.flex,
  Channel.twist || Channel.lateral => Scope.asym,
  Channel.speed => Scope.speed,
  Channel.stoop => Scope.warn,
};

String channelLabel(Channel c) => switch (c) {
  Channel.flexion => 'FLEXION',
  Channel.twist => 'TWIST',
  Channel.lateral => 'SIDE BEND',
  Channel.speed => 'SPEED',
  Channel.stoop => 'STOOP',
};

/// Horizontal meter for one channel: value bar, threshold tick, red when active.
class ChannelBar extends StatelessWidget {
  final String label;
  final String unit;
  final double value;
  final double threshold;
  final double max;
  final bool active;
  final bool enabled;
  final Color color;
  const ChannelBar({
    super.key,
    required this.label,
    required this.unit,
    required this.value,
    required this.threshold,
    required this.max,
    required this.active,
    required this.color,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final v = value.abs().clamp(0, max) / max;
    final t = threshold / max;
    return Semantics(
      label:
          '$label ${value.abs().toStringAsFixed(0)} $unit, threshold ${threshold.toStringAsFixed(0)}'
          '${active ? ', over threshold' : ''}',
      child: Opacity(
        opacity: enabled ? 1 : 0.35,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: labelStyle,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${value.abs().toStringAsFixed(0)}$unit',
                  style: monoStyle.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: active ? Scope.error : Scope.text,
                  ),
                ),
                Text(
                  '  / ${threshold.toStringAsFixed(0)}$unit',
                  style: labelStyle,
                ),
              ],
            ),
            const SizedBox(height: 6),
            LayoutBuilder(
              builder: (ctx, c) {
                return SizedBox(
                  height: 18,
                  child: Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Scope.surface2,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 80),
                        width: c.maxWidth * v,
                        decoration: BoxDecoration(
                          color: active ? Scope.error : color,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      Positioned(
                        left: (c.maxWidth * t).clamp(0, c.maxWidth - 2),
                        top: 0,
                        bottom: 0,
                        child: Container(width: 2, color: Scope.accent),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Oscilloscope trace of the last few seconds of frames.
class ScopePainter extends CustomPainter {
  final List<Frame> frames;
  final PipelineConfig cfg;
  ScopePainter(this.frames, this.cfg);

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = Scope.line
      ..strokeWidth = 1;
    for (var i = 1; i < 10; i++) {
      final x = size.width * i / 10;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var i = 1; i < 6; i++) {
      final y = size.height * i / 6;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    const yMin = -15.0, yMax = 75.0;
    double y(double v) =>
        size.height -
        (v.clamp(yMin, yMax) - yMin) / (yMax - yMin) * size.height;
    final th = Paint()
      ..color = Scope.accent.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    for (final v in [
      cfg.flexionThresholdDeg,
      cfg.twistThresholdDeg,
      cfg.speedThresholdDps / 2,
    ]) {
      _dashed(canvas, y(v), size.width, th);
    }
    if (frames.length < 2) return;
    final n = frames.length;
    double x(int i) => size.width * i / (n - 1);
    void trace(double Function(Frame) f, Color c, double w) {
      final p = Path()..moveTo(0, y(f(frames[0])));
      for (var i = 1; i < n; i++) {
        p.lineTo(x(i), y(f(frames[i])));
      }
      canvas.drawPath(
        p,
        Paint()
          ..color = c
          ..strokeWidth = w
          ..style = PaintingStyle.stroke,
      );
    }

    trace((f) => f.speed.abs() / 2, Scope.speed, 1.5);
    trace((f) => f.twist.abs(), Scope.asym, 2);
    trace((f) => f.flexion, Scope.flex, 2.5);
  }

  void _dashed(Canvas c, double y, double w, Paint p) {
    for (double x = 0; x < w; x += 9) {
      c.drawLine(Offset(x, y), Offset(x + 5, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant ScopePainter old) => true;
}

class MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String? sub;
  final Color? color;
  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    this.sub,
    this.color,
  });
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: labelStyle),
          const SizedBox(height: 6),
          Text(
            value,
            style: monoStyle.copyWith(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: color ?? Scope.accent,
            ),
          ),
          if (sub != null) ...[
            const SizedBox(height: 4),
            Text(sub!, style: labelStyle.copyWith(letterSpacing: 0)),
          ],
        ],
      ),
    ),
  );
}

class SectionHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  const SectionHeader(this.eyebrow, this.title, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(eyebrow, style: labelStyle.copyWith(color: Scope.accent)),
        const SizedBox(height: 2),
        Text(
          title,
          style: monoStyle.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

/// Required wording on every result screen (G10 copy rule).
class BoundaryNote extends StatelessWidget {
  const BoundaryNote({super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      border: const Border(left: BorderSide(color: Scope.warn, width: 3)),
      color: Scope.warn.withValues(alpha: 0.08),
    ),
    child: const Text(
      'LiftRight measures movement against your thresholds from camera keypoints. It does not '
      'diagnose, predict injury, or tell you how much to lift. "Within thresholds" is not a safety rating.',
      style: TextStyle(color: Scope.muted, fontSize: 13),
    ),
  );
}
