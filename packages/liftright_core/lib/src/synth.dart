import 'dart:math' as math;
import 'math.dart';

/// Seeded xorshift32 + Box-Muller normal generator (matches synth.js).
class NormalRng {
  int _s;
  NormalRng(int seed) : _s = (seed & 0xffffffff) == 0 ? 1 : seed & 0xffffffff;
  double _u() {
    _s ^= (_s << 13) & 0xffffffff;
    _s ^= _s >> 17;
    _s ^= (_s << 5) & 0xffffffff;
    return _s / 4294967296;
  }

  double next() {
    final a = math.max(_u(), 1e-12), b = _u();
    return math.sqrt(-2 * math.log(a)) * math.cos(2 * math.pi * b);
  }
}

class SegmentPose {
  final double yaw, pitch, roll;
  const SegmentPose(this.yaw, this.pitch, this.roll);
  static const zero = SegmentPose(0, 0, 0);
}

class Pose {
  final SegmentPose thorax, pelvis;
  const Pose(this.thorax, this.pelvis);
}

class LiftSpec {
  final double thoraxPeak, pelvisPeak, twistPeak, lateralPeak;
  final double descendS, holdS, ascendS, restS;
  const LiftSpec({
    this.thoraxPeak = 60,
    this.pelvisPeak = 30,
    this.twistPeak = 0,
    this.lateralPeak = 0,
    this.descendS = 1.2,
    this.holdS = 0.5,
    this.ascendS = 1.2,
    this.restS = 1.5,
  });
  double get duration => descendS + holdS + ascendS + restS;

  static const hinge = LiftSpec(thoraxPeak: 65, pelvisPeak: 42, descendS: 1.4, ascendS: 1.4);
  static const stoop = LiftSpec(thoraxPeak: 75, pelvisPeak: 18, descendS: 1.3, ascendS: 1.3);
  static const twisting = LiftSpec(thoraxPeak: 55, pelvisPeak: 35, twistPeak: 28, lateralPeak: 6);
  static const fast = LiftSpec(thoraxPeak: 65, pelvisPeak: 40, descendS: 0.55, ascendS: 0.55);
}

double ease(double x) => x <= 0 ? 0 : (x >= 1 ? 1 : 0.5 - 0.5 * math.cos(math.pi * x));

class LiftScript {
  final List<(double, LiftSpec)> _segs = [];
  late final double total;
  LiftScript(List<LiftSpec> lifts, {double leadS = 2}) {
    var t = leadS;
    for (final l in lifts) {
      _segs.add((t, l));
      t += l.duration;
    }
    total = t;
  }

  Pose at(double time) {
    (double, LiftSpec)? seg;
    for (final s in _segs) {
      if (time >= s.$1) seg = s;
    }
    if (seg == null) return const Pose(SegmentPose.zero, SegmentPose.zero);
    final l = seg.$2, x = time - seg.$1;
    double k;
    if (x < l.descendS) {
      k = ease(x / l.descendS);
    } else if (x < l.descendS + l.holdS) {
      k = 1;
    } else if (x < l.descendS + l.holdS + l.ascendS) {
      k = 1 - ease((x - l.descendS - l.holdS) / l.ascendS);
    } else {
      k = 0;
    }
    return Pose(SegmentPose(k * l.twistPeak, k * l.thoraxPeak, k * l.lateralPeak),
        SegmentPose(0, k * l.pelvisPeak, 0));
  }
}

class SynthOptions {
  final int seed;
  final double gyroNoise, accNoise;
  final Vec3 thoraxBias, pelvisBias;
  final SegmentPose? thoraxMount, pelvisMount;
  const SynthOptions({
    this.seed = 7,
    this.gyroNoise = 0.005,
    this.accNoise = 0.04,
    this.thoraxBias = Vec3.zero,
    this.pelvisBias = Vec3.zero,
    this.thoraxMount,
    this.pelvisMount,
  });
}

class SynthSample {
  final double t;
  final ImuSample thorax, pelvis;
  final Pose truth;
  const SynthSample(this.t, this.thorax, this.pelvis, this.truth);
}

/// Body-frame accel/gyro from a scripted pose trajectory. Streams lazily so the
/// app can run it as an infinite simulated sensor.
class SynthGenerator {
  final Pose Function(double) poseAt;
  final double fs;
  final SynthOptions opts;
  final NormalRng _n;
  late final Quat _mT, _mP;
  static const _h = 1e-3;
  static const _rThor = Vec3(0, 0, 0.45), _rPelv = Vec3(0, 0, 0.1);

  SynthGenerator(this.poseAt, {this.fs = 100, this.opts = const SynthOptions()})
      : _n = NormalRng(opts.seed) {
    final tm = opts.thoraxMount, pm = opts.pelvisMount;
    _mT = tm == null ? Quat.identity : Quat.euler(tm.yaw, tm.pitch, tm.roll);
    _mP = pm == null ? Quat.identity : Quat.euler(pm.yaw, pm.pitch, pm.roll);
  }

  Quat _q(double t, bool thorax) {
    final p = poseAt(t);
    final s = thorax ? p.thorax : p.pelvis;
    return Quat.euler(s.yaw, s.pitch, s.roll);
  }

  Vec3 _pos(double t, bool thorax) => _q(t, thorax).rotate(thorax ? _rThor : _rPelv);

  ImuSample _sensor(double t, bool thorax) {
    final q0 = _q(t, thorax), q1 = _q(t + _h, thorax);
    final dq = (q0.conj * q1).normalized;
    final s = math.sqrt(dq.x * dq.x + dq.y * dq.y + dq.z * dq.z);
    final ang = 2 * math.atan2(s, dq.w);
    final wBody = s < 1e-12
        ? Vec3.zero
        : Vec3(dq.x / s * ang / _h, dq.y / s * ang / _h, dq.z / s * ang / _h);
    final pm = _pos(t - _h, thorax), p0 = _pos(t, thorax), pp = _pos(t + _h, thorax);
    final aW = (pp - p0 * 2 + pm) * (1 / (_h * _h));
    final fW = aW + const Vec3(0, 0, gravity);
    final fBody = q0.conj.rotate(fW);
    final mi = (thorax ? _mT : _mP).conj;
    final bias = thorax ? opts.thoraxBias : opts.pelvisBias;
    final acc = mi.rotate(fBody);
    final gyro = mi.rotate(wBody);
    return ImuSample(
      Vec3(acc.x + opts.accNoise * _n.next(), acc.y + opts.accNoise * _n.next(),
          acc.z + opts.accNoise * _n.next()),
      Vec3(gyro.x + bias.x + opts.gyroNoise * _n.next(),
          gyro.y + bias.y + opts.gyroNoise * _n.next(),
          gyro.z + bias.z + opts.gyroNoise * _n.next()),
    );
  }

  SynthSample sampleAt(int i) {
    final t = i / fs;
    return SynthSample(t, _sensor(t, true), _sensor(t, false), poseAt(t));
  }

  List<SynthSample> generate(double durationS) =>
      List.generate((durationS * fs).round(), sampleAt);
}

/// Calibration recording: 3 s still stance + 2.5 s slow forward bend.
({List<SynthSample> still, List<SynthSample> bend}) calibrationRecording(
    [SynthOptions opts = const SynthOptions()]) {
  const staticS = 3.0, bendS = 2.5;
  Pose pose(double t) {
    final k = t < staticS ? 0.0 : ease((t - staticS) / bendS);
    return Pose(SegmentPose(0, 40 * k, 0), SegmentPose(0, 25 * k, 0));
  }

  final s = SynthGenerator(pose, opts: opts).generate(staticS + bendS);
  return (
    still: s.sublist(0, 300),
    bend: s.sublist(320, 530),
  );
}
