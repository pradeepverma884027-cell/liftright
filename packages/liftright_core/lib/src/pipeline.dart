import 'dart:math' as math;
import 'calibration.dart';
import 'config.dart';
import 'math.dart';

enum Channel { flexion, twist, lateral, speed, jerk }

/// 6-axis Mahony complementary filter (no magnetometer).
class OrientationFilter {
  final PipelineConfig cfg;
  Quat q = Quat.identity;
  Vec3 _integ = Vec3.zero;
  bool _init = false;
  OrientationFilter(this.cfg);

  Quat update(Vec3 acc, Vec3 gyro, double dt) {
    final am = acc.norm;
    if (!_init && am > 0) {
      final au = acc * (1 / am);
      final axis = au.cross(Vec3.up);
      final ang = math.acos(au.z.clamp(-1.0, 1.0));
      q = axis.norm < 1e-9 ? Quat.identity : Quat.axisAngle(axis, ang);
      _init = true;
    }
    var g = gyro;
    if (am > 0 && (am - gravity).abs() / gravity < cfg.accelTrust) {
      final a = acc * (1 / am);
      final e = a.cross(q.upInBody);
      _integ = _integ + e * (cfg.ki * dt);
      g = g + e * cfg.kp + _integ;
    }
    final dq = q * Quat(0, g.x, g.y, g.z);
    q = Quat(q.w + 0.5 * dq.w * dt, q.x + 0.5 * dq.x * dt,
            q.y + 0.5 * dq.y * dt, q.z + 0.5 * dq.z * dt)
        .normalized;
    return q;
  }
}

/// 2nd-order Butterworth low-pass (bilinear transform).
class Lowpass {
  late final double _b0, _b1, _b2, _a1, _a2;
  double? _x1;
  double _x2 = 0, _y1 = 0, _y2 = 0;
  Lowpass(double fc, double fs) {
    final k = math.tan(math.pi * fc / fs), k2 = k * k, r = math.sqrt2;
    final a0 = 1 + r * k + k2;
    _b0 = k2 / a0;
    _b1 = 2 * k2 / a0;
    _b2 = k2 / a0;
    _a1 = 2 * (k2 - 1) / a0;
    _a2 = (1 - r * k + k2) / a0;
  }
  double call(double x) {
    if (_x1 == null) {
      _x1 = _x2 = _y1 = _y2 = x;
      return x;
    }
    final y = _b0 * x + _b1 * _x1! + _b2 * _x2 - _a1 * _y1 - _a2 * _y2;
    _x2 = _x1!;
    _x1 = x;
    _y2 = _y1;
    _y1 = y;
    return y;
  }
}

/// Threshold channel with debounce, hysteresis and refractory period.
class ThresholdChannel {
  final double threshold;
  final PipelineConfig cfg;
  double? _aboveSince;
  bool active = false;
  double _lastFired = double.negativeInfinity;
  ThresholdChannel(this.threshold, this.cfg);

  /// Returns true when an alert fires on this sample.
  bool update(double value, double tMs) {
    final v = value.abs();
    var fired = false;
    if (!active) {
      if (v > threshold) {
        _aboveSince ??= tMs;
        if (tMs - _aboveSince! >= cfg.debounceMs) {
          active = true;
          if (tMs - _lastFired >= cfg.refractoryMs) {
            fired = true;
            _lastFired = tMs;
          }
        }
      } else {
        _aboveSince = null;
      }
    } else if (v < threshold * (1 - cfg.hysteresisFrac)) {
      active = false;
      _aboveSince = null;
    }
    return fired;
  }
}

class RepPeak {
  double inclination = 0, flexion = 0, twist = 0, lateral = 0, speed = 0, jerk = 0;
  Map<String, double> toJson() => {
        'inclination': inclination,
        'flexion': flexion,
        'twist': twist,
        'lateral': lateral,
        'speed': speed,
        'jerk': jerk,
      };
}

class RepEvent {
  final int index;
  final double startMs, durationMs;
  final RepPeak peak;
  final Set<Channel> flags;
  RepEvent(this.index, this.startMs, this.durationMs, this.peak, this.flags);
  bool get withinThresholds => flags.isEmpty;
  Map<String, Object> toJson() => {
        'index': index,
        'startMs': startMs.round(),
        'durationMs': durationMs.round(),
        'peak': peak.toJson(),
        'flags': flags.map((f) => f.name).toList(),
      };
}

class Exposure {
  double neutral = 0, moderate = 0, awkward = 0; // seconds, ISO 11226 bands
  Map<String, double> toJson() =>
      {'neutral': neutral, 'moderate': moderate, 'awkward': awkward};
}

class Frame {
  final double tMs, inclination, flexion, lateral, twist, speed, jerk;
  final Map<Channel, bool> active;
  final List<Channel> alerts;
  final RepEvent? rep;
  final int repCount;
  const Frame({
    required this.tMs,
    required this.inclination,
    required this.flexion,
    required this.lateral,
    required this.twist,
    required this.speed,
    required this.jerk,
    required this.active,
    required this.alerts,
    required this.rep,
    required this.repCount,
  });
}

/// Raw sample pair kept for on-device replay (F-08).
class RawPair {
  final double tMs;
  final ImuSample thorax, pelvis;
  const RawPair(this.tMs, this.thorax, this.pelvis);
}

/// The full deterministic pipeline. Feed paired samples at [PipelineConfig.sampleRateHz].
class LiftPipeline {
  final PipelineConfig cfg;
  final PairCalibration cal;
  final double _dt;
  late final OrientationFilter _fT = OrientationFilter(cfg), _fP = OrientationFilter(cfg);
  late final List<Lowpass> _lpAcc =
      List.generate(3, (_) => Lowpass(cfg.jerkLowpassHz, cfg.sampleRateHz));
  late final Lowpass _lpJerk = Lowpass(cfg.jerkLowpassHz, cfg.sampleRateHz);
  late final ThresholdChannel _chFlex = ThresholdChannel(cfg.flexionThresholdDeg, cfg),
      _chTwist = ThresholdChannel(cfg.twistThresholdDeg, cfg),
      _chLat = ThresholdChannel(cfg.lateralThresholdDeg, cfg),
      _chSpeed = ThresholdChannel(cfg.speedThresholdDps, cfg),
      _chJerk = ThresholdChannel(cfg.jerkThreshold, cfg);

  Vec3? _prevAccF;
  double _twist = 0, _tMs = 0;
  double? _stillSince, _slipSince;
  bool _inRep = false;
  double _repStart = 0;
  RepPeak _peak = RepPeak();
  Set<Channel> _flags = {};
  int repCount = 0;
  final Exposure exposure = Exposure();
  final Map<Channel, int> alertCounts = {for (final c in Channel.values) c: 0};
  final Set<String> dataQualityFlags = {};
  bool slipSuspected = false;

  /// Ring buffer of the last [ringSeconds] of raw samples (F-08).
  final int ringSeconds;
  final List<RawPair> _ring = [];

  LiftPipeline({this.cfg = const PipelineConfig(), this.cal = PairCalibration.identity, this.ringSeconds = 10})
      : _dt = 1 / cfg.sampleRateHz;

  double get elapsedMs => _tMs;
  List<RawPair> get ringBuffer => List.unmodifiable(_ring);

  Frame push(ImuSample thoraxRaw, ImuSample pelvisRaw) {
    _tMs += _dt * 1000;
    _ring.add(RawPair(_tMs, thoraxRaw, pelvisRaw));
    final maxRing = (ringSeconds * cfg.sampleRateHz).round();
    if (_ring.length > maxRing) _ring.removeRange(0, _ring.length - maxRing);

    final th = cal.thorax.apply(thoraxRaw);
    final pv = cal.pelvis.apply(pelvisRaw);
    final qt = _fT.update(th.acc, th.gyro, _dt);
    final qp = _fP.update(pv.acc, pv.gyro, _dt);

    final inclination = qt.pitchDeg;
    final flexion = qt.pitchDeg - qp.pitchDeg;
    final lateral = qt.rollDeg - qp.rollDeg;

    _twist += (qt.upInBody.dot(th.gyro) - qp.upInBody.dot(pv.gyro)) * _dt * rad2deg;
    final still = th.gyro.norm * rad2deg < cfg.stillGyroDps &&
        pv.gyro.norm * rad2deg < cfg.stillGyroDps;
    if (still && inclination.abs() < cfg.uprightDeg) {
      _stillSince ??= _tMs;
      if (_tMs - _stillSince! >= cfg.stillMs) {
        _twist *= math.exp(-_dt / cfg.twistRelaxTauS);
      }
    } else {
      _stillSince = null;
    }

    // F-06 slip detection: still and upright, yet pelvis tilted or thorax rolled
    // beyond slipDeg from the calibrated neutral for slipMs.
    final slipNow = still &&
        inclination.abs() < cfg.uprightDeg &&
        (qp.pitchDeg.abs() > cfg.slipDeg ||
            qp.rollDeg.abs() > cfg.slipDeg ||
            qt.rollDeg.abs() > cfg.slipDeg);
    if (slipNow) {
      _slipSince ??= _tMs;
      if (_tMs - _slipSince! >= cfg.slipMs && !slipSuspected) {
        slipSuspected = true;
        dataQualityFlags.add('possible_sensor_slip');
      }
    } else {
      _slipSince = null;
    }

    final speed = th.gyro.y * rad2deg;

    final accF = Vec3(_lpAcc[0](th.acc.x), _lpAcc[1](th.acc.y), _lpAcc[2](th.acc.z));
    var jerk = 0.0;
    if (_prevAccF != null) jerk = _lpJerk((accF - _prevAccF!).norm / _dt);
    _prevAccF = accF;

    final absInc = inclination.abs();
    if (inclination < 0 || absInc > 60) {
      exposure.awkward += _dt;
    } else if (absInc > 20) {
      exposure.moderate += _dt;
    } else {
      exposure.neutral += _dt;
    }

    final alerts = <Channel>[];
    void fire(Channel c, bool fired, bool enabled) {
      if (fired && enabled) {
        alerts.add(c);
        alertCounts[c] = alertCounts[c]! + 1;
      }
    }

    fire(Channel.flexion, _chFlex.update(flexion, _tMs), cfg.flexionEnabled);
    fire(Channel.twist, _chTwist.update(_twist, _tMs), cfg.asymmetryEnabled);
    fire(Channel.lateral, _chLat.update(lateral, _tMs), cfg.asymmetryEnabled);
    fire(Channel.speed,
        _chSpeed.update(absInc > cfg.repStartDeg ? speed : 0, _tMs), cfg.speedEnabled);
    fire(Channel.jerk, _chJerk.update(jerk, _tMs), cfg.jerkAlerts);

    RepEvent? rep;
    if (!_inRep && inclination > cfg.repStartDeg) {
      _inRep = true;
      _repStart = _tMs;
      _flags = {};
      _peak = RepPeak();
    }
    if (_inRep) {
      _peak
        ..inclination = math.max(_peak.inclination, inclination)
        ..flexion = math.max(_peak.flexion, flexion)
        ..twist = math.max(_peak.twist, _twist.abs())
        ..lateral = math.max(_peak.lateral, lateral.abs())
        ..speed = math.max(_peak.speed, speed.abs())
        ..jerk = math.max(_peak.jerk, jerk);
      if (_chFlex.active && cfg.flexionEnabled) _flags.add(Channel.flexion);
      if (_chTwist.active && cfg.asymmetryEnabled) _flags.add(Channel.twist);
      if (_chLat.active && cfg.asymmetryEnabled) _flags.add(Channel.lateral);
      if (_chSpeed.active && cfg.speedEnabled) _flags.add(Channel.speed);
      if (inclination < cfg.repEndDeg) {
        final duration = _tMs - _repStart;
        _inRep = false;
        if (duration >= cfg.repMinMs) {
          repCount += 1;
          rep = RepEvent(repCount, _repStart, duration, _peak, _flags);
        }
      }
    }

    return Frame(
      tMs: _tMs,
      inclination: inclination,
      flexion: flexion,
      lateral: lateral,
      twist: _twist,
      speed: speed,
      jerk: jerk,
      active: {
        Channel.flexion: _chFlex.active,
        Channel.twist: _chTwist.active,
        Channel.lateral: _chLat.active,
        Channel.speed: _chSpeed.active,
        Channel.jerk: _chJerk.active,
      },
      alerts: alerts,
      rep: rep,
      repCount: repCount,
    );
  }
}
