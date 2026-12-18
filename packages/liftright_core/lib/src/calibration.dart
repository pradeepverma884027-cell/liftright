import 'dart:math' as math;
import 'math.dart';

class CalibrationQuality {
  final double accelMagnitudeError;
  final double gyroNoiseDps;
  final double mountTiltDeg;
  final bool headingResolved;
  const CalibrationQuality({
    required this.accelMagnitudeError,
    required this.gyroNoiseDps,
    required this.mountTiltDeg,
    required this.headingResolved,
  });

  /// F-02 quality gate: accel error < 5 %, gyro noise < 3 deg/s.
  bool get ok => accelMagnitudeError < 0.05 && gyroNoiseDps < 3;

  Map<String, Object> toJson() => {
        'accErr': accelMagnitudeError,
        'gyroNoiseDps': gyroNoiseDps,
        'mountTiltDeg': mountTiltDeg,
        'headingResolved': headingResolved,
      };
}

/// Per-sensor calibration: corrected = mount * (raw - bias).
class SensorCalibration {
  final Vec3 bias;
  final Quat mount;
  final CalibrationQuality quality;
  const SensorCalibration(this.bias, this.mount, this.quality);

  static const identity = SensorCalibration(
      Vec3.zero,
      Quat.identity,
      CalibrationQuality(
          accelMagnitudeError: 0,
          gyroNoiseDps: 0,
          mountTiltDeg: 0,
          headingResolved: false));

  ImuSample apply(ImuSample s) =>
      ImuSample(mount.rotate(s.acc), mount.rotate(s.gyro - bias));

  /// Build from a still-stance window (>= 10 samples, PRD: >= 3 s) and an
  /// optional slow forward-bend window that resolves heading.
  factory SensorCalibration.fromRecording(List<ImuSample> still,
      [List<ImuSample>? bend]) {
    if (still.length < 10) {
      throw ArgumentError('calibration: need >= 10 static samples');
    }
    var a = Vec3.zero, g = Vec3.zero;
    for (final s in still) {
      a = a + s.acc;
      g = g + s.gyro;
    }
    final n = still.length.toDouble();
    a = a * (1 / n);
    final bias = g * (1 / n);
    var gyroVar = 0.0;
    for (final s in still) {
      final d = s.gyro - bias;
      gyroVar += d.dot(d);
    }
    gyroVar /= n;
    final au = a.unit;
    final axis = au.cross(Vec3.up);
    final angle = math.acos(au.z.clamp(-1.0, 1.0));
    var mount = axis.norm < 1e-9 ? Quat.identity : Quat.axisAngle(axis, angle);

    var headingResolved = false;
    if (bend != null && bend.length >= 10) {
      var w = Vec3.zero;
      for (final s in bend) {
        w = w + mount.rotate(s.gyro - bias);
      }
      final h = Vec3(w.x, w.y, 0);
      if (h.norm > 1e-3) {
        final yaw = math.atan2(h.y, h.x) - math.pi / 2;
        mount = Quat.axisAngle(Vec3.up, -yaw) * mount;
        headingResolved = true;
      }
    }
    return SensorCalibration(
        bias,
        mount,
        CalibrationQuality(
          accelMagnitudeError: (a.norm - gravity).abs() / gravity,
          gyroNoiseDps: math.sqrt(gyroVar) * rad2deg,
          mountTiltDeg: angle * rad2deg,
          headingResolved: headingResolved,
        ));
  }

  Map<String, Object> toJson() => {
        'bias': bias.toList(),
        'mount': mount.toList(),
        'quality': quality.toJson(),
      };

  factory SensorCalibration.fromJson(Map<String, dynamic> j) {
    final q = j['quality'] as Map<String, dynamic>;
    return SensorCalibration(
      Vec3.fromList((j['bias'] as List).cast<num>()),
      Quat.fromList((j['mount'] as List).cast<num>()),
      CalibrationQuality(
        accelMagnitudeError: (q['accErr'] as num).toDouble(),
        gyroNoiseDps: (q['gyroNoiseDps'] as num).toDouble(),
        mountTiltDeg: (q['mountTiltDeg'] as num).toDouble(),
        headingResolved: q['headingResolved'] as bool,
      ),
    );
  }
}

class PairCalibration {
  final SensorCalibration thorax;
  final SensorCalibration pelvis;
  const PairCalibration(this.thorax, this.pelvis);
  static const identity =
      PairCalibration(SensorCalibration.identity, SensorCalibration.identity);
  bool get ok => thorax.quality.ok && pelvis.quality.ok;
}
