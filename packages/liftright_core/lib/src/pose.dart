import 'dart:math' as math;

const rad2deg = 180 / math.pi;
const deg2rad = math.pi / 180;

/// The body landmarks LiftRight uses. Names match BlazePose / ML Kit.
enum Lm {
  nose,
  leftShoulder,
  rightShoulder,
  leftHip,
  rightHip,
  leftKnee,
  rightKnee,
  leftAnkle,
  rightAnkle,
}

/// One keypoint in image pixels: x right, y down. z is the pose model's
/// relative depth on roughly the same scale as x (smaller = closer to the
/// camera), as ML Kit and BlazePose report it. Depth is the least reliable
/// coordinate, so only the twist channel uses it.
class Landmark {
  final double x, y, z, likelihood;
  const Landmark(this.x, this.y, [this.z = 0, this.likelihood = 1]);

  Landmark operator +(Landmark o) =>
      Landmark(x + o.x, y + o.y, z + o.z, math.min(likelihood, o.likelihood));
  Landmark operator -(Landmark o) =>
      Landmark(x - o.x, y - o.y, z - o.z, math.min(likelihood, o.likelihood));
  Landmark operator *(double k) => Landmark(x * k, y * k, z * k, likelihood);
  double get length2d => math.sqrt(x * x + y * y);

  List<double> toList() => [x, y, z, likelihood];
  static Landmark fromList(List l) => Landmark(
      (l[0] as num).toDouble(),
      (l[1] as num).toDouble(),
      (l[2] as num).toDouble(),
      (l[3] as num).toDouble());
}

Landmark mid(Landmark a, Landmark b) => (a + b) * 0.5;

/// Keypoints for one camera frame. Holds no image data.
class PoseFrame {
  final double tMs;
  final Map<Lm, Landmark> lm;
  const PoseFrame(this.tMs, this.lm);

  bool has(Lm l, double minLikelihood) =>
      (lm[l]?.likelihood ?? 0) >= minLikelihood;
  bool hasAll(Iterable<Lm> ls, double minLikelihood) =>
      ls.every((l) => has(l, minLikelihood));

  Map<String, Object> toJson() => {
        't': tMs,
        'lm': {for (final e in lm.entries) e.key.name: e.value.toList()},
      };
  static PoseFrame fromJson(Map<String, dynamic> j) => PoseFrame(
        (j['t'] as num).toDouble(),
        {
          for (final e in (j['lm'] as Map).entries)
            Lm.values.byName(e.key as String):
                Landmark.fromList(e.value as List)
        },
      );
}

/// Wraps an angle in degrees to (-180, 180].
double wrapDeg(double a) {
  var x = (a + 180) % 360;
  if (x < 0) x += 360;
  return x - 180;
}

/// Image-plane angle of a vector from "straight up", in degrees. Positive
/// leans toward image right.
double uprightAngleDeg(Landmark v) => math.atan2(v.x, -v.y) * rad2deg;

/// Axial trunk twist: signed angle from the hip line to the shoulder line,
/// measured in the plane perpendicular to the trunk (hip-mid -> shoulder-mid),
/// so a forward bend doesn't distort it. Uses the model's depth estimate:
/// image (x, y down, z smaller = closer) is mapped to a right-handed
/// (x, up, toward-camera) frame.
double axialTwistDeg(Landmark ls, Landmark rs, Landmark lh, Landmark rh) {
  List<double> w(Landmark v) => [v.x, -v.y, -v.z];
  final d = _unit(w(mid(ls, rs) - mid(lh, rh)));
  List<double> perp(List<double> v) {
    final k = _dot(v, d);
    return [v[0] - k * d[0], v[1] - k * d[1], v[2] - k * d[2]];
  }

  final s = perp(w(ls - rs)), h = perp(w(lh - rh));
  final c = [
    h[1] * s[2] - h[2] * s[1],
    h[2] * s[0] - h[0] * s[2],
    h[0] * s[1] - h[1] * s[0],
  ];
  return math.atan2(_dot(d, c), _dot(h, s)) * rad2deg;
}

double _dot(List<double> a, List<double> b) =>
    a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
List<double> _unit(List<double> v) {
  final n = math.sqrt(_dot(v, v));
  return n == 0 ? [0, 1, 0] : [v[0] / n, v[1] / n, v[2] / n];
}

/// Interior knee flexion (0 = straight leg) from hip, knee and ankle.
double kneeFlexionDeg(Landmark hip, Landmark knee, Landmark ankle) {
  final a = hip - knee, b = ankle - knee;
  final cos = (a.x * b.x + a.y * b.y) / (a.length2d * b.length2d);
  return 180 - math.acos(cos.clamp(-1.0, 1.0)) * rad2deg;
}

/// One-Euro filter (Casiez et al., CHI 2012): smooths jitter at rest and
/// keeps lag low during fast movement. Handles irregular frame times.
class OneEuro {
  final double minCutoff, beta, dCutoff;
  double? _x, _dx, _t;
  OneEuro(this.minCutoff, this.beta, this.dCutoff);

  static double _alpha(double cutoff, double dt) {
    final tau = 1 / (2 * math.pi * cutoff);
    return 1 / (1 + tau / dt);
  }

  void reset() => _x = _dx = _t = null;

  double call(double x, double tMs) {
    if (_x == null || _t == null || tMs <= _t!) {
      _x = x;
      _dx = 0;
      _t = tMs;
      return x;
    }
    final dt = (tMs - _t!) / 1000;
    _t = tMs;
    final dx = (x - _x!) / dt;
    _dx = _dx! + _alpha(dCutoff, dt) * (dx - _dx!);
    final cutoff = minCutoff + beta * _dx!.abs();
    _x = _x! + _alpha(cutoff, dt) * (x - _x!);
    return _x!;
  }
}

/// First-order low-pass for irregular sample times.
class Ema {
  final double cutoffHz;
  double? _y, _t;
  Ema(this.cutoffHz);
  void reset() => _y = _t = null;
  double call(double x, double tMs) {
    if (_y == null || _t == null || tMs <= _t!) {
      _y = x;
      _t = tMs;
      return x;
    }
    final dt = (tMs - _t!) / 1000;
    _t = tMs;
    final a = OneEuro._alpha(cutoffHz, dt);
    return _y = _y! + a * (x - _y!);
  }
}
