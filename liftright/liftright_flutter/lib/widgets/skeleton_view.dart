// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liftright_core/liftright_core.dart';

import '../pose/pose_source.dart';
import '../theme.dart';

const _bones = [
  (Lm.leftShoulder, Lm.rightShoulder),
  (Lm.leftHip, Lm.rightHip),
  (Lm.leftShoulder, Lm.leftHip),
  (Lm.rightShoulder, Lm.rightHip),
  (Lm.leftHip, Lm.leftKnee),
  (Lm.leftKnee, Lm.leftAnkle),
  (Lm.rightHip, Lm.rightKnee),
  (Lm.rightKnee, Lm.rightAnkle),
];

/// Camera (or demo) picture with the tracked keypoints and trunk line drawn
/// on top, so the lifter can check they are fully in view.
class SkeletonView extends StatelessWidget {
  final PoseSource source;
  final PoseFrame? pose;
  final bool alert;
  final double minLikelihood;
  const SkeletonView({
    super.key,
    required this.source,
    required this.pose,
    this.alert = false,
    this.minLikelihood = 0.5,
  });

  @override
  Widget build(BuildContext context) {
    final size = source.imageSize ?? const Size(720, 1000);
    return AspectRatio(
      aspectRatio: size.width / size.height,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: alert ? Scope.error : Scope.line,
            width: alert ? 4 : 1,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRect(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox.fromSize(
                  size: size,
                  child: source.buildPreview(context),
                ),
              ),
            ),
            CustomPaint(
              painter: SkeletonPainter(
                pose,
                size,
                mirrored: source.mirrored,
                minLikelihood: minLikelihood,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SkeletonPainter extends CustomPainter {
  final PoseFrame? pose;
  final Size image;
  final bool mirrored;
  final double minLikelihood;
  SkeletonPainter(
    this.pose,
    this.image, {
    this.mirrored = false,
    this.minLikelihood = 0.5,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final p = pose;
    if (p == null) return;
    final sx = size.width / image.width, sy = size.height / image.height;
    Offset? at(Lm l) {
      final m = p.lm[l];
      if (m == null || m.likelihood < minLikelihood) return null;
      final x = mirrored ? image.width - m.x : m.x;
      return Offset(x * sx, m.y * sy);
    }

    final bone = Paint()
      ..color = Scope.accent
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final (a, b) in _bones) {
      final pa = at(a), pb = at(b);
      if (pa != null && pb != null) canvas.drawLine(pa, pb, bone);
    }
    final ls = at(Lm.leftShoulder),
        rs = at(Lm.rightShoulder),
        lh = at(Lm.leftHip),
        rh = at(Lm.rightHip);
    if (ls != null && rs != null && lh != null && rh != null) {
      canvas.drawLine(
        (lh + rh) / 2,
        (ls + rs) / 2,
        Paint()
          ..color = Scope.flex
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      );
    }
    final dot = Paint()..color = Scope.text;
    for (final l in Lm.values) {
      final o = at(l);
      if (o != null) canvas.drawCircle(o, 4, dot);
    }
  }

  @override
  bool shouldRepaint(covariant SkeletonPainter old) => old.pose != pose;
}

/// Which body parts the camera currently sees, for setup guidance.
({bool trunk, bool legs}) visibility(PoseFrame? f, double minLikelihood) => (
  trunk: f != null && f.hasAll(trunkLandmarks, minLikelihood),
  legs:
      f != null &&
      (f.hasAll([Lm.leftKnee, Lm.leftAnkle], minLikelihood) ||
          f.hasAll([Lm.rightKnee, Lm.rightAnkle], minLikelihood)),
);
