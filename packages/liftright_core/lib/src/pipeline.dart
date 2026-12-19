import 'dart:math' as math;
import 'calibration.dart';
import 'config.dart';
import 'pose.dart';

/// Coaching channels. All values are computed with fixed formulas from pose
/// keypoints; the only learned component is the keypoint detector itself.
enum Channel { flexion, twist, lateral, speed, stoop }

/// Threshold channel with debounce, hysteresis and refractory period.
class ThresholdChannel {
  final double threshold;
  final PipelineConfig cfg;
  double? _aboveSince;
  bool active = false;
  double _lastFired = double.negativeInfinity;
  final double debounceMs;
  ThresholdChannel(this.threshold, this.cfg, {double? debounceMs})
      : debounceMs = debounceMs ?? cfg.debounceMs;

  /// Returns true when an alert fires on this sample.
  bool update(double value, double tMs) {
    final v = value.isNaN ? 0.0 : value.abs();
    var fired = false;
    if (!active) {
      if (v > threshold) {
        _aboveSince ??= tMs;
        if (tMs - _aboveSince! >= debounceMs) {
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

  /// Forget a partial debounce (used when tracking is lost).
  void pause() => _aboveSince = null;
}

/// Per-rep peaks. [lateral] and [kneeFlexion] are null when the camera view
/// can't measure them.
class RepPeak {
  double flexion = 0, twist = 0, speed = 0;
  double? lateral, kneeFlexion;
  Map<String, Object?> toJson() => {
        'flexion': flexion,
        'twist': twist,
        'lateral': lateral,
        'speed': speed,
        'kneeFlexion': kneeFlexion,
      };
  static RepPeak fromJson(Map<String, dynamic> j) => RepPeak()
    ..flexion = (j['flexion'] as num).toDouble()
    ..twist = (j['twist'] as num).toDouble()
    ..speed = (j['speed'] as num).toDouble()
    ..lateral = (j['lateral'] as num?)?.toDouble()
    ..kneeFlexion = (j['kneeFlexion'] as num?)?.toDouble();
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

/// Time in ISO 11226 trunk-inclination bands, seconds.
class Exposure {
  double neutral = 0, moderate = 0, awkward = 0;
  Map<String, double> toJson() =>
      {'neutral': neutral, 'moderate': moderate, 'awkward': awkward};
}

class Frame {
  final double tMs;

  /// False when the trunk keypoints weren't seen; values are then the last
  /// known ones and no cues are given.
  final bool tracking;
  final double flexion, twist, speed;
  final double? lateral, kneeFlexion;
  final Map<Channel, bool> active;
  final List<Channel> alerts;
  final RepEvent? rep;
  final int repCount;
  const Frame({
    required this.tMs,
    required this.tracking,
    required this.flexion,
    required this.twist,
    required this.speed,
    required this.lateral,
    required this.kneeFlexion,
    required this.active,
    required this.alerts,
    required this.rep,
    required this.repCount,
  });
}

/// Camera pipeline: pose keypoints in, channel values, cues and reps out.
class PosePipeline {
  final PipelineConfig cfg;
  final PoseCalibration cal;
  final int ringSeconds;

  late final OneEuro _fFlex = _euro(), _fLat = _euro(), _fKnee = _euro();
  late final OneEuro _fTwist =
      OneEuro(cfg.twistMinCutoffHz, cfg.twistBeta, cfg.filterDCutoffHz);
  late final Ema _fSpeed = Ema(cfg.speedCutoffHz);
  late final ThresholdChannel _chFlex =
          ThresholdChannel(cfg.flexionThresholdDeg, cfg),
      _chTwist = ThresholdChannel(cfg.twistThresholdDeg, cfg),
      _chLat = ThresholdChannel(cfg.lateralThresholdDeg, cfg),
      _chSpeed = ThresholdChannel(cfg.speedThresholdDps, cfg,
          debounceMs: cfg.debounceMs / 2),
      _chStoop = ThresholdChannel(cfg.stoopTrunkDeg, cfg);

  double? _lastT, _lastTracked, _prevFlex, _viewOddSince, _lastRaw, _lastRawT;
  int glitchFrames = 0;
  double _flex = 0, _twist = 0, _speed = 0;
  double? _lat, _knee;
  bool _inRep = false;
  double _repStart = 0;
  RepPeak _peak = RepPeak();
  Set<Channel> _flags = {};
  int repCount = 0;
  double trackedMs = 0, lostMs = 0;
  final Exposure exposure = Exposure();
  final Map<Channel, int> alertCounts = {for (final c in Channel.values) c: 0};
  final Set<String> _flagsQ = {};
  final List<PoseFrame> _ring = [];

  PosePipeline(
      {this.cfg = const PipelineConfig(),
      required this.cal,
      this.ringSeconds = 10});

  OneEuro _euro() =>
      OneEuro(cfg.filterMinCutoffHz, cfg.filterBeta, cfg.filterDCutoffHz);

  bool get canMeasureLateral => cal.view == CameraView.front;
  bool get canMeasureStoop => cal.view == CameraView.side;

  /// Keypoints of the last [ringSeconds], for on-device replay (F-08).
  List<PoseFrame> get ringBuffer => List.unmodifiable(_ring);

  /// Data-quality flags for the session summary.
  Set<String> get dataQualityFlags {
    final total = trackedMs + lostMs;
    return {
      ..._flagsQ,
      if (total > 0 && lostMs / total > 0.1) 'tracking_lost',
    };
  }

  Frame push(PoseFrame f) {
    final t = f.tMs;
    final dt = _lastT == null ? 0.0 : math.max(0.0, t - _lastT!);
    _lastT = t;
    _ring.add(f);
    while (_ring.isNotEmpty && t - _ring.first.tMs > ringSeconds * 1000) {
      _ring.removeAt(0);
    }

    if (!f.hasAll(trunkLandmarks, cfg.minLikelihood)) return _lost(t, dt);
    _lastTracked = t;
    trackedMs += dt;

    final ls = f.lm[Lm.leftShoulder]!, rs = f.lm[Lm.rightShoulder]!;
    final lh = f.lm[Lm.leftHip]!, rh = f.lm[Lm.rightHip]!;
    final sm = mid(ls, rs), hm = mid(lh, rh), v = sm - hm;
    final rel = wrapDeg(uprightAngleDeg(v) - cal.uprightDeg);

    double flexRaw;
    double? latRaw;
    if (cal.view == CameraView.side) {
      flexRaw = rel * cal.facing;
    } else {
      // Front view: the trunk looks shorter as it bends toward the camera.
      final ratio = (v.length2d / cal.trunkLengthPx).clamp(0.0, 1.0);
      final mag = math.acos(ratio) * rad2deg;
      final leaningBack = v.z > 0.15 * cal.trunkLengthPx;
      flexRaw = leaningBack ? -mag : mag;
      latRaw = rel;
    }

    // Keypoint glitch gate: a trunk angle jump no human can make in one frame
    // is dropped, and speed is not computed across it.
    final rawPrev = _lastRaw, rawPrevT = _lastRawT;
    _lastRaw = flexRaw;
    _lastRawT = t;
    if (rawPrev != null && t > rawPrevT!) {
      final rate = (flexRaw - rawPrev).abs() / ((t - rawPrevT) / 1000);
      if (rate > cfg.maxTrunkRateDps) {
        glitchFrames++;
        _prevFlex = null;
        return _frame(t, true, const [], null);
      }
    }

    var twistRaw = wrapDeg(axialTwistDeg(ls, rs, lh, rh) - cal.twistOffsetDeg);
    // Pose models occasionally swap left and right; a twist past 90 degrees
    // is physically implausible, so treat it as a swap.
    if (twistRaw.abs() > 90) twistRaw = wrapDeg(twistRaw + 180);

    double? kneeRaw;
    if (cal.view == CameraView.side) kneeRaw = _kneeFlexion(f);

    final flex = _flex = _fFlex(flexRaw, t);
    _twist = _fTwist(twistRaw, t);
    _lat = latRaw == null ? null : _fLat(latRaw, t);
    _knee = kneeRaw == null ? null : _fKnee(kneeRaw, t);
    if (_prevFlex != null && dt > 0) {
      _speed = _fSpeed((flex - _prevFlex!) / (dt / 1000), t);
    }
    _prevFlex = flex;

    _checkView(t, f, v);

    final sec = dt / 1000;
    if (flex < -10 || flex > 60) {
      exposure.awkward += sec;
    } else if (flex > 20) {
      exposure.moderate += sec;
    } else {
      exposure.neutral += sec;
    }

    final alerts = <Channel>[];
    void fire(Channel c, bool fired, bool enabled) {
      if (fired && enabled) {
        alerts.add(c);
        alertCounts[c] = alertCounts[c]! + 1;
      }
    }

    final stoopValue =
        (_knee != null && _knee! < cfg.stoopKneeDeg) ? flex : 0.0;
    fire(Channel.flexion, _chFlex.update(flex, t), cfg.flexionEnabled);
    fire(Channel.twist, _chTwist.update(_twist, t), cfg.asymmetryEnabled);
    fire(Channel.lateral, _chLat.update(_lat ?? 0, t),
        cfg.asymmetryEnabled && canMeasureLateral);
    fire(Channel.speed, _chSpeed.update(flex.abs() > 10 ? _speed : 0, t),
        cfg.speedEnabled);
    fire(Channel.stoop, _chStoop.update(stoopValue, t),
        cfg.stoopEnabled && canMeasureStoop);

    RepEvent? rep;
    if (!_inRep && flex > cfg.repStartDeg) {
      _inRep = true;
      _repStart = t;
      _flags = {};
      _peak = RepPeak()
        ..lateral = canMeasureLateral ? 0 : null
        ..kneeFlexion = null;
    }
    if (_inRep) {
      if (flex > _peak.flexion) {
        _peak.flexion = flex;
        _peak.kneeFlexion = _knee; // knee bend at the deepest point
      }
      _peak.twist = math.max(_peak.twist, _twist.abs());
      _peak.speed = math.max(_peak.speed, _speed.abs());
      if (_lat != null) {
        _peak.lateral = math.max(_peak.lateral ?? 0, _lat!.abs());
      }
      if (_chFlex.active && cfg.flexionEnabled) _flags.add(Channel.flexion);
      if (_chTwist.active && cfg.asymmetryEnabled) _flags.add(Channel.twist);
      if (_chLat.active && cfg.asymmetryEnabled && canMeasureLateral) {
        _flags.add(Channel.lateral);
      }
      if (_chSpeed.active && cfg.speedEnabled) _flags.add(Channel.speed);
      if (_chStoop.active && cfg.stoopEnabled && canMeasureStoop) {
        _flags.add(Channel.stoop);
      }
      if (flex < cfg.repEndDeg) {
        final duration = t - _repStart;
        _inRep = false;
        if (duration >= cfg.repMinMs) {
          repCount += 1;
          rep = RepEvent(repCount, _repStart, duration, _peak, _flags);
        }
      }
    }
    return _frame(t, true, alerts, rep);
  }

  Frame _lost(double t, double dt) {
    lostMs += dt;
    for (final c in [_chFlex, _chTwist, _chLat, _chSpeed, _chStoop]) {
      c.pause();
    }
    if (_inRep && _lastTracked != null && t - _lastTracked! > cfg.maxGapMs) {
      _inRep = false; // can't vouch for a rep we didn't see
      _flagsQ.add('rep_dropped_tracking');
    }
    _prevFlex = null;
    return _frame(t, false, const [], null);
  }

  double? _kneeFlexion(PoseFrame f) {
    // Use the leg the model is more confident about (the near side).
    double? best, bestLike;
    for (final (h, k, a) in [
      (Lm.leftHip, Lm.leftKnee, Lm.leftAnkle),
      (Lm.rightHip, Lm.rightKnee, Lm.rightAnkle),
    ]) {
      if (!f.hasAll([h, k, a], cfg.minLikelihood)) continue;
      final like = math.min(f.lm[k]!.likelihood, f.lm[a]!.likelihood);
      if (bestLike == null || like > bestLike) {
        bestLike = like;
        best = kneeFlexionDeg(f.lm[h]!, f.lm[k]!, f.lm[a]!);
      }
    }
    return best;
  }

  /// Flags a camera that moved or a lifter who turned after calibration:
  /// while upright, the shoulder-width ratio should match the calibrated view.
  void _checkView(double t, PoseFrame f, Landmark trunk) {
    if (_flex.abs() > 15) {
      _viewOddSince = null;
      return;
    }
    final ratio = (f.lm[Lm.leftShoulder]! - f.lm[Lm.rightShoulder]!).length2d /
        trunk.length2d;
    final odd = cal.view == CameraView.side
        ? ratio > PoseCalibration.frontRatio
        : ratio < PoseCalibration.sideRatio;
    if (odd) {
      _viewOddSince ??= t;
      if (t - _viewOddSince! >= cfg.viewChangeMs) _flagsQ.add('view_changed');
    } else {
      _viewOddSince = null;
    }
  }

  Frame _frame(double t, bool tracking, List<Channel> alerts, RepEvent? rep) =>
      Frame(
        tMs: t,
        tracking: tracking,
        flexion: _flex,
        twist: _twist,
        speed: _speed,
        lateral: _lat,
        kneeFlexion: _knee,
        active: {
          Channel.flexion: _chFlex.active,
          Channel.twist: _chTwist.active,
          Channel.lateral: _chLat.active,
          Channel.speed: _chSpeed.active,
          Channel.stoop: _chStoop.active,
        },
        alerts: alerts,
        rep: rep,
        repCount: repCount,
      );
}
