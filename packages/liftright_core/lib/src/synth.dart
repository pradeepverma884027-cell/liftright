import 'dart:math' as math;
import 'calibration.dart';
import 'pose.dart';

/// Seeded xorshift32 + Box-Muller normal generator (deterministic tests).
class NormalRng {
  int _s;
  NormalRng(int seed) : _s = (seed & 0xffffffff) == 0 ? 1 : seed & 0xffffffff;
  double uniform() {
    _s ^= (_s << 13) & 0xffffffff;
    _s ^= _s >> 17;
    _s ^= (_s << 5) & 0xffffffff;
    return _s / 4294967296;
  }

  double next() {
    final a = math.max(uniform(), 1e-12), b = uniform();
    return math.sqrt(-2 * math.log(a)) * math.cos(2 * math.pi * b);
  }
}

/// Ground-truth body angles, degrees.
class BodyState {
  final double trunk, knee, twist, lateral;
  const BodyState(
      {this.trunk = 0, this.knee = 0, this.twist = 0, this.lateral = 0});
}

/// One lift: descend to the peak, hold, come back up, rest.
class LiftSpec {
  final double trunkPeak, kneePeak, twistPeak, lateralPeak;
  final double descendS, holdS, ascendS, restS;
  const LiftSpec({
    this.trunkPeak = 45,
    this.kneePeak = 80,
    this.twistPeak = 0,
    this.lateralPeak = 0,
    this.descendS = 1.2,
    this.holdS = 0.5,
    this.ascendS = 1.2,
    this.restS = 1.5,
  });
  double get duration => descendS + holdS + ascendS + restS;

  /// Knees bent, trunk moderately inclined.
  static const squat =
      LiftSpec(trunkPeak: 42, kneePeak: 90, descendS: 1.4, ascendS: 1.4);

  /// Knees nearly straight, trunk well forward.
  static const stoop =
      LiftSpec(trunkPeak: 72, kneePeak: 8, descendS: 1.3, ascendS: 1.3);
  static const twisting = LiftSpec(trunkPeak: 40, kneePeak: 70, twistPeak: 32);
  static const sideBend =
      LiftSpec(trunkPeak: 30, kneePeak: 50, lateralPeak: 20);
  static const fast =
      LiftSpec(trunkPeak: 50, kneePeak: 80, descendS: 0.45, ascendS: 0.45);
}

double ease(double x) =>
    x <= 0 ? 0 : (x >= 1 ? 1 : 0.5 - 0.5 * math.cos(math.pi * x));

class LiftScript {
  final List<(double, LiftSpec)> _segs = [];
  late final double total;
  LiftScript(List<LiftSpec> lifts, {double leadS = 2}) {
    var t = leadS;
    for (final l in lifts) {
      _segs.add((t, l));
      t += l.duration;
    }
    total = t + 1;
  }

  BodyState at(double tS) {
    for (final (t0, l) in _segs) {
      final u = tS - t0;
      if (u < 0 || u >= l.duration) continue;
      double k;
      if (u < l.descendS) {
        k = ease(u / l.descendS);
      } else if (u < l.descendS + l.holdS) {
        k = 1;
      } else if (u < l.descendS + l.holdS + l.ascendS) {
        k = 1 - ease((u - l.descendS - l.holdS) / l.ascendS);
      } else {
        k = 0;
      }
      return BodyState(
          trunk: l.trunkPeak * k,
          knee: l.kneePeak * k,
          twist: l.twistPeak * k,
          lateral: l.lateralPeak * k);
    }
    return const BodyState();
  }
}

/// Simulated phone camera.
class CameraSetup {
  /// Direction the lifter faces, measured from "toward the camera" (0 =
  /// front view, 90 = side view facing image-right, -90 facing image-left).
  final double bodyYawDeg;
  final double rollDeg; // phone not level
  final double pxPerMeter, cx, cy;
  final double noisePx, depthNoisePx;

  /// Probability per frame that the trunk keypoints are missed.
  final double dropout;
  const CameraSetup({
    this.bodyYawDeg = 90,
    this.rollDeg = 0,
    this.pxPerMeter = 420,
    this.cx = 360,
    this.cy = 900,
    this.noisePx = 2.0,
    this.depthNoisePx = 10.0,
    this.dropout = 0,
  });
  static const side = CameraSetup();
  static const front = CameraSetup(bodyYawDeg: 0);
}

class _V {
  final double x, y, z;
  const _V(this.x, this.y, this.z);
  _V operator +(_V o) => _V(x + o.x, y + o.y, z + o.z);
  _V operator -(_V o) => _V(x - o.x, y - o.y, z - o.z);
  _V operator *(double k) => _V(x * k, y * k, z * k);
  double dot(_V o) => x * o.x + y * o.y + z * o.z;
  _V cross(_V o) => _V(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);
  _V get unit {
    final n = math.sqrt(dot(this));
    return this * (1 / n);
  }
}

/// Renders a 3D skeleton doing a [LiftScript] into noisy 2D(+depth) keypoints,
/// like a pose model would report them. World: X right, Y up, Z toward camera.
class PoseSynth {
  final LiftScript? script;
  final CameraSetup camera;
  final NormalRng _rng;
  static const trunkLen = 0.52,
      shoulderW = 0.38,
      hipW = 0.30,
      thighLen = 0.45,
      shankLen = 0.44;

  PoseSynth({this.script, this.camera = CameraSetup.side, int seed = 1})
      : _rng = NormalRng(seed);

  BodyState truthAt(double tMs) => script?.at(tMs / 1000) ?? const BodyState();

  PoseFrame frameAt(double tMs, {BodyState? state, double sway = 0.4}) {
    final s = state ?? truthAt(tMs);
    final sw = BodyState(
      trunk: s.trunk + sway * math.sin(tMs / 700),
      knee: s.knee,
      twist: s.twist,
      lateral: s.lateral + sway * 0.5 * math.sin(tMs / 900),
    );
    return _render(tMs, sw);
  }

  PoseFrame _render(double tMs, BodyState s) {
    final yaw = camera.bodyYawDeg * deg2rad;
    const up = _V(0, 1, 0);
    final fwd = _V(math.sin(yaw), 0, math.cos(yaw));
    final left = up.cross(fwd);
    final th = s.trunk * deg2rad,
        ph = s.lateral * deg2rad,
        ps = s.twist * deg2rad;
    final d = up * (math.cos(th) * math.cos(ph)) +
        fwd * math.sin(th) +
        left * (math.cos(th) * math.sin(ph));
    // Axial rotation of the shoulder line about the trunk axis (Rodrigues;
    // the hip line is perpendicular to the trunk when there's no side bend).
    final l0 = (left - d * left.dot(d)).unit;
    final lS = l0 * math.cos(ps) + d.cross(l0) * math.sin(ps);

    final a = s.knee * 0.55 * deg2rad, b = s.knee * 0.45 * deg2rad;
    final thigh = (up * -math.cos(a) + fwd * math.sin(a)).unit;
    final shank = (up * -math.cos(b) - fwd * math.sin(b)).unit;

    const hm = _V(0, 0, 0);
    final lh = hm + left * (hipW / 2), rh = hm - left * (hipW / 2);
    final lk = lh + thigh * thighLen, rk = rh + thigh * thighLen;
    final la = lk + shank * shankLen, ra = rk + shank * shankLen;
    final sm = hm + d * trunkLen;
    final ls = sm + lS * (shoulderW / 2), rs = sm - lS * (shoulderW / 2);
    final nose = sm + d * 0.22 + fwd * 0.09;

    final groundY = la.y; // feet on the floor
    final roll = camera.rollDeg * deg2rad;
    final drop = _rng.uniform() < camera.dropout;
    Landmark proj(_V p, {bool trunk = false}) {
      final x = p.x, y = p.y - groundY;
      final xr = x * math.cos(roll) - y * math.sin(roll);
      final yr = x * math.sin(roll) + y * math.cos(roll);
      final k = camera.pxPerMeter;
      return Landmark(
        camera.cx + k * xr + camera.noisePx * _rng.next(),
        camera.cy - k * yr + camera.noisePx * _rng.next(),
        -k * p.z + camera.depthNoisePx * _rng.next(),
        drop && trunk ? 0.1 : 0.95,
      );
    }

    return PoseFrame(tMs, {
      Lm.nose: proj(nose),
      Lm.leftShoulder: proj(ls, trunk: true),
      Lm.rightShoulder: proj(rs, trunk: true),
      Lm.leftHip: proj(lh, trunk: true),
      Lm.rightHip: proj(rh, trunk: true),
      Lm.leftKnee: proj(lk),
      Lm.rightKnee: proj(rk),
      Lm.leftAnkle: proj(la),
      Lm.rightAnkle: proj(ra),
    });
  }

  /// Frames at [fps] for the whole script (or [seconds]); [jitterMs] varies
  /// frame spacing like a real camera.
  List<PoseFrame> generate(
      {double fps = 30, double? seconds, double jitterMs = 0}) {
    final end = (seconds ?? script?.total ?? 5) * 1000;
    final out = <PoseFrame>[];
    for (var t = 0.0; t < end;) {
      out.add(frameAt(t));
      t += 1000 / fps + jitterMs * (_rng.uniform() * 2 - 1);
    }
    return out;
  }

  /// 3 s of standing still for calibration.
  List<PoseFrame> calibrationFrames({double fps = 30, double seconds = 3}) => [
        for (var i = 0; i < fps * seconds; i++)
          frameAt(i * 1000 / fps, state: const BodyState()),
      ];
}

/// Convenience: calibrate from a synthetic standing recording.
PoseCalibration synthCalibration(CameraSetup camera, {int seed = 99}) {
  final r = PoseCalibration.fromFrames(
      PoseSynth(camera: camera, seed: seed).calibrationFrames());
  if (!r.ok) throw StateError('synthetic calibration failed: ${r.problems}');
  return r.calibration!;
}
