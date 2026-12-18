import 'dart:math' as math;

const double gravity = 9.80665;
const double rad2deg = 180 / math.pi;
const double deg2rad = math.pi / 180;

/// Immutable 3-vector.
class Vec3 {
  final double x, y, z;
  const Vec3(this.x, this.y, this.z);
  static const zero = Vec3(0, 0, 0);
  static const up = Vec3(0, 0, 1);

  factory Vec3.fromList(List<num> l) =>
      Vec3(l[0].toDouble(), l[1].toDouble(), l[2].toDouble());
  List<double> toList() => [x, y, z];

  Vec3 operator +(Vec3 o) => Vec3(x + o.x, y + o.y, z + o.z);
  Vec3 operator -(Vec3 o) => Vec3(x - o.x, y - o.y, z - o.z);
  Vec3 operator *(double s) => Vec3(x * s, y * s, z * s);
  double dot(Vec3 o) => x * o.x + y * o.y + z * o.z;
  Vec3 cross(Vec3 o) =>
      Vec3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);
  double get norm => math.sqrt(x * x + y * y + z * z);
  Vec3 get unit {
    final n = norm;
    return n > 0 ? this * (1 / n) : zero;
  }

  double operator [](int i) => i == 0 ? x : (i == 1 ? y : z);

  @override
  String toString() => 'Vec3($x, $y, $z)';
}

/// Unit quaternion (w, x, y, z), body -> world.
class Quat {
  final double w, x, y, z;
  const Quat(this.w, this.x, this.y, this.z);
  static const identity = Quat(1, 0, 0, 0);

  factory Quat.axisAngle(Vec3 axis, double angle) {
    final u = axis.unit, s = math.sin(angle / 2);
    return Quat(math.cos(angle / 2), u.x * s, u.y * s, u.z * s);
  }

  /// ZYX: yaw(z) * pitch(y) * roll(x), degrees.
  factory Quat.euler(double yawDeg, double pitchDeg, double rollDeg) =>
      Quat.axisAngle(Vec3.up, yawDeg * deg2rad) *
      Quat.axisAngle(const Vec3(0, 1, 0), pitchDeg * deg2rad) *
      Quat.axisAngle(const Vec3(1, 0, 0), rollDeg * deg2rad);

  factory Quat.fromList(List<num> l) => Quat(l[0].toDouble(),
      l[1].toDouble(), l[2].toDouble(), l[3].toDouble());
  List<double> toList() => [w, x, y, z];

  Quat operator *(Quat b) => Quat(
        w * b.w - x * b.x - y * b.y - z * b.z,
        w * b.x + x * b.w + y * b.z - z * b.y,
        w * b.y - x * b.z + y * b.w + z * b.x,
        w * b.z + x * b.y - y * b.x + z * b.w,
      );
  Quat get conj => Quat(w, -x, -y, -z);
  Quat get normalized {
    final n = math.sqrt(w * w + x * x + y * y + z * z);
    return Quat(w / n, x / n, y / n, z / n);
  }

  /// Rotate v by this quaternion.
  Vec3 rotate(Vec3 v) {
    final r = this * Quat(0, v.x, v.y, v.z) * conj;
    return Vec3(r.x, r.y, r.z);
  }

  /// World-up expressed in the body frame.
  Vec3 get upInBody => Vec3(2 * (x * z - w * y), 2 * (y * z + w * x),
      w * w - x * x - y * y + z * z);

  /// Sagittal pitch (+ forward bend) in degrees.
  double get pitchDeg =>
      math.asin((-upInBody.x).clamp(-1.0, 1.0)) * rad2deg;

  /// Lateral roll (+ lean right) in degrees.
  double get rollDeg {
    final u = upInBody;
    return math.atan2(u.y, u.z) * rad2deg;
  }
}

/// One IMU sample: specific force (m/s^2) and angular rate (rad/s).
class ImuSample {
  final Vec3 acc;
  final Vec3 gyro;
  const ImuSample(this.acc, this.gyro);
}
