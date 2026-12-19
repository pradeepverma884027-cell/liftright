/// Pipeline configuration for camera-based (pose keypoint) analysis.
/// Angles in degrees, speeds in deg/s, times in ms.
class PipelineConfig {
  /// Trunk inclination (hip-mid -> shoulder-mid vs vertical). A camera sees
  /// the trunk line, not the lumbar curve, so this includes hip flexion.
  final double flexionThresholdDeg;
  final double
      twistThresholdDeg; // provisional: from the model's depth estimate
  final double lateralThresholdDeg; // front view only
  final double speedThresholdDps; // provisional
  /// Stooping: trunk past [stoopTrunkDeg] while knees bent less than
  /// [stoopKneeDeg] (side view only).
  final double stoopTrunkDeg, stoopKneeDeg;
  final double debounceMs, hysteresisFrac, refractoryMs;
  final double repStartDeg, repEndDeg, repMinMs;

  /// Landmarks below this likelihood are treated as not seen.
  final double minLikelihood;

  /// Tracking gap after which an in-progress rep is abandoned.
  final double maxGapMs;

  /// One-Euro filter (Casiez 2012) for keypoint-derived angles.
  final double filterMinCutoffHz, filterBeta, filterDCutoffHz;

  /// Twist relies on the model's depth estimate, which is much noisier, so it
  /// gets a slower filter.
  final double twistMinCutoffHz, twistBeta;

  /// Frames implying a faster trunk movement than this are keypoint glitches.
  final double maxTrunkRateDps;
  final double speedCutoffHz;
  final double viewChangeMs;
  final bool flexionEnabled, asymmetryEnabled, speedEnabled, stoopEnabled;

  const PipelineConfig({
    this.flexionThresholdDeg = 45,
    this.twistThresholdDeg = 20,
    this.lateralThresholdDeg = 12,
    this.speedThresholdDps = 90,
    this.stoopTrunkDeg = 40,
    this.stoopKneeDeg = 25,
    this.debounceMs = 200,
    this.hysteresisFrac = 0.1,
    this.refractoryMs = 2000,
    this.repStartDeg = 20,
    this.repEndDeg = 12,
    this.repMinMs = 600,
    this.minLikelihood = 0.5,
    this.maxGapMs = 1000,
    this.filterMinCutoffHz = 1.5,
    this.filterBeta = 0.03,
    this.filterDCutoffHz = 1.0,
    this.twistMinCutoffHz = 0.5,
    this.twistBeta = 0.004,
    this.maxTrunkRateDps = 600,
    this.speedCutoffHz = 3.0,
    this.viewChangeMs = 2000,
    this.flexionEnabled = true,
    this.asymmetryEnabled = true,
    this.speedEnabled = true,
    this.stoopEnabled = true,
  });

  /// Allowed user ranges (S-01). Values outside are clamped.
  static const flexionRange = (20.0, 75.0);
  static const twistRange = (10.0, 40.0);
  static const lateralRange = (5.0, 25.0);
  static const speedRange = (30.0, 240.0);

  PipelineConfig withThresholds({
    double? flexion,
    double? twist,
    double? lateral,
    double? speed,
    bool? flexionEnabled,
    bool? asymmetryEnabled,
    bool? speedEnabled,
    bool? stoopEnabled,
  }) {
    double c(double? v, double cur, (double, double) r) =>
        (v ?? cur).clamp(r.$1, r.$2).toDouble();
    return PipelineConfig(
      flexionThresholdDeg: c(flexion, flexionThresholdDeg, flexionRange),
      twistThresholdDeg: c(twist, twistThresholdDeg, twistRange),
      lateralThresholdDeg: c(lateral, lateralThresholdDeg, lateralRange),
      speedThresholdDps: c(speed, speedThresholdDps, speedRange),
      stoopTrunkDeg: stoopTrunkDeg,
      stoopKneeDeg: stoopKneeDeg,
      debounceMs: debounceMs,
      hysteresisFrac: hysteresisFrac,
      refractoryMs: refractoryMs,
      repStartDeg: repStartDeg,
      repEndDeg: repEndDeg,
      repMinMs: repMinMs,
      minLikelihood: minLikelihood,
      maxGapMs: maxGapMs,
      filterMinCutoffHz: filterMinCutoffHz,
      filterBeta: filterBeta,
      filterDCutoffHz: filterDCutoffHz,
      twistMinCutoffHz: twistMinCutoffHz,
      twistBeta: twistBeta,
      maxTrunkRateDps: maxTrunkRateDps,
      speedCutoffHz: speedCutoffHz,
      viewChangeMs: viewChangeMs,
      flexionEnabled: flexionEnabled ?? this.flexionEnabled,
      asymmetryEnabled: asymmetryEnabled ?? this.asymmetryEnabled,
      speedEnabled: speedEnabled ?? this.speedEnabled,
      stoopEnabled: stoopEnabled ?? this.stoopEnabled,
    );
  }

  Map<String, Object> thresholdsJson() => {
        'flexion': flexionThresholdDeg,
        'twist': twistThresholdDeg,
        'lateral': lateralThresholdDeg,
        'speed': speedThresholdDps,
      };
}
