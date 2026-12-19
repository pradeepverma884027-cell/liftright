import 'dart:math' as math;
import 'config.dart';
import 'pose.dart';

/// Where the camera sees the lifter from. Chosen by calibration.
enum CameraView {
  /// Camera at the lifter's side: flexion, speed and stooping are measured
  /// directly. Side bend can't be seen.
  side,

  /// Camera in front: side bend is measured directly; flexion comes from
  /// trunk foreshortening (less accurate).
  front,
}

/// Problems that make a calibration recording unusable, with user advice.
enum CalibrationProblem {
  notEnoughFrames('Hold still in view for 3 seconds.'),
  notVisible(
      'Make sure your shoulders, hips and knees are all in the picture.'),
  notStill('Stand still while the camera calibrates.'),
  notUpright('Stand upright, and keep the phone level.'),
  angledView(
      'Place the phone directly to your side or directly in front, not at an angle.');

  final String advice;
  const CalibrationProblem(this.advice);
}

const trunkLandmarks = [
  Lm.leftShoulder,
  Lm.rightShoulder,
  Lm.leftHip,
  Lm.rightHip
];

/// Neutral standing reference for one camera placement. Pure geometry from
/// keypoints: no image is kept.
class PoseCalibration {
  final String? id;
  final CameraView view;

  /// Side view: +1 when the lifter faces image-right, -1 image-left.
  final int facing;

  /// Image angle of the upright trunk; absorbs camera roll.
  final double uprightDeg;
  final double trunkLengthPx;
  final double shoulderTorsoRatio, hipTorsoRatio;

  /// Shoulder-vs-hip horizontal angle at rest; removes model depth bias.
  final double twistOffsetDeg;
  final double meanLikelihood;
  final DateTime? createdAt;

  const PoseCalibration({
    this.id,
    required this.view,
    required this.facing,
    required this.uprightDeg,
    required this.trunkLengthPx,
    required this.shoulderTorsoRatio,
    required this.hipTorsoRatio,
    required this.twistOffsetDeg,
    required this.meanLikelihood,
    this.createdAt,
  });

  PoseCalibration withId(String id, DateTime createdAt) => PoseCalibration(
        id: id,
        view: view,
        facing: facing,
        uprightDeg: uprightDeg,
        trunkLengthPx: trunkLengthPx,
        shoulderTorsoRatio: shoulderTorsoRatio,
        hipTorsoRatio: hipTorsoRatio,
        twistOffsetDeg: twistOffsetDeg,
        meanLikelihood: meanLikelihood,
        createdAt: createdAt,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'view': view.name,
        'facing': facing,
        'uprightDeg': uprightDeg,
        'trunkLengthPx': trunkLengthPx,
        'shoulderTorsoRatio': shoulderTorsoRatio,
        'hipTorsoRatio': hipTorsoRatio,
        'twistOffsetDeg': twistOffsetDeg,
        'meanLikelihood': meanLikelihood,
        'createdAt': createdAt?.toUtc().toIso8601String(),
      };

  static PoseCalibration fromJson(Map<String, dynamic> j) => PoseCalibration(
        id: j['id'] as String?,
        view: CameraView.values.byName(j['view'] as String),
        facing: j['facing'] as int,
        uprightDeg: (j['uprightDeg'] as num).toDouble(),
        trunkLengthPx: (j['trunkLengthPx'] as num).toDouble(),
        shoulderTorsoRatio: (j['shoulderTorsoRatio'] as num).toDouble(),
        hipTorsoRatio: (j['hipTorsoRatio'] as num).toDouble(),
        twistOffsetDeg: (j['twistOffsetDeg'] as num).toDouble(),
        meanLikelihood: (j['meanLikelihood'] as num).toDouble(),
        createdAt: j['createdAt'] == null
            ? null
            : DateTime.parse(j['createdAt'] as String),
      );

  /// Shoulder width / trunk length below this is a side view, above
  /// [frontRatio] a front view; in between the camera is at an angle.
  static const sideRatio = 0.35, frontRatio = 0.55;
  static const minFrames = 30;

  /// Builds a calibration from ~3 s of the lifter standing still and upright.
  static CalibrationResult fromFrames(List<PoseFrame> frames,
      [PipelineConfig cfg = const PipelineConfig()]) {
    if (frames.length < minFrames) {
      return const CalibrationResult.failed(
          [CalibrationProblem.notEnoughFrames]);
    }
    final ok = frames
        .where((f) => f.hasAll(trunkLandmarks, cfg.minLikelihood))
        .toList();
    if (ok.length < 0.7 * frames.length || ok.length < minFrames) {
      return const CalibrationResult.failed([CalibrationProblem.notVisible]);
    }
    final angles = <double>[],
        lengths = <double>[],
        sRatio = <double>[],
        hRatio = <double>[];
    final twists = <double>[], noseSide = <double>[], likes = <double>[];
    for (final f in ok) {
      final ls = f.lm[Lm.leftShoulder]!, rs = f.lm[Lm.rightShoulder]!;
      final lh = f.lm[Lm.leftHip]!, rh = f.lm[Lm.rightHip]!;
      final sm = mid(ls, rs), hm = mid(lh, rh), v = sm - hm;
      final len = v.length2d;
      angles.add(uprightAngleDeg(v));
      lengths.add(len);
      sRatio.add((ls - rs).length2d / len);
      hRatio.add((lh - rh).length2d / len);
      twists.add(axialTwistDeg(ls, rs, lh, rh));
      final nose = f.lm[Lm.nose];
      if (nose != null && nose.likelihood >= cfg.minLikelihood) {
        noseSide.add(nose.x - sm.x);
      }
      likes
          .add(trunkLandmarks.map((l) => f.lm[l]!.likelihood).reduce(math.min));
    }
    final problems = <CalibrationProblem>[];
    final lenMed = _median(lengths);
    if (_sd(angles) > 3 || _sd(lengths) / lenMed > 0.05) {
      problems.add(CalibrationProblem.notStill);
    }
    final upright = _median(angles);
    if (upright.abs() > 20) problems.add(CalibrationProblem.notUpright);
    final ratio = _median(sRatio);
    CameraView? view;
    if (ratio < sideRatio) {
      view = CameraView.side;
    } else if (ratio > frontRatio) {
      view = CameraView.front;
    } else {
      problems.add(CalibrationProblem.angledView);
    }
    var facing = 1;
    if (view == CameraView.side) {
      final ns = noseSide.isEmpty ? 0.0 : _median(noseSide);
      if (ns.abs() < 0.03 * lenMed) {
        problems.add(
            CalibrationProblem.notVisible); // can't tell which way they face
      }
      facing = ns >= 0 ? 1 : -1;
    }
    if (problems.isNotEmpty) return CalibrationResult.failed(problems);
    return CalibrationResult(
      PoseCalibration(
        view: view!,
        facing: facing,
        uprightDeg: upright,
        trunkLengthPx: lenMed,
        shoulderTorsoRatio: ratio,
        hipTorsoRatio: _median(hRatio),
        twistOffsetDeg: _median(twists),
        meanLikelihood: likes.reduce((a, b) => a + b) / likes.length,
      ),
      const [],
    );
  }
}

class CalibrationResult {
  final PoseCalibration? calibration;
  final List<CalibrationProblem> problems;
  const CalibrationResult(this.calibration, this.problems);
  const CalibrationResult.failed(this.problems) : calibration = null;
  bool get ok => calibration != null;
}

double _median(List<double> xs) {
  final s = [...xs]..sort();
  final n = s.length;
  return n.isOdd ? s[n ~/ 2] : (s[n ~/ 2 - 1] + s[n ~/ 2]) / 2;
}

double _sd(List<double> xs) {
  final m = xs.reduce((a, b) => a + b) / xs.length;
  return math.sqrt(
      xs.map((x) => (x - m) * (x - m)).reduce((a, b) => a + b) / xs.length);
}
