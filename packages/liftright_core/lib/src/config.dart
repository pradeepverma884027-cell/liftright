/// Pipeline configuration. Defaults match PRD v1.1 §04.
class PipelineConfig {
  final double sampleRateHz;
  final double kp, ki, accelTrust;
  final double flexionThresholdDeg;
  final double twistThresholdDeg;
  final double lateralThresholdDeg;
  final double speedThresholdDps; // provisional
  final double jerkThreshold;
  final bool jerkAlerts;
  final double jerkLowpassHz;
  final double debounceMs, hysteresisFrac, refractoryMs;
  final double repStartDeg, repEndDeg, repMinMs;
  final double stillGyroDps, stillMs, twistRelaxTauS, uprightDeg;
  final double slipDeg, slipMs;
  final bool flexionEnabled, asymmetryEnabled, speedEnabled;

  const PipelineConfig({
    this.sampleRateHz = 100,
    this.kp = 1.0,
    this.ki = 0.05,
    this.accelTrust = 0.08,
    this.flexionThresholdDeg = 30,
    this.twistThresholdDeg = 15,
    this.lateralThresholdDeg = 10,
    this.speedThresholdDps = 90,
    this.jerkThreshold = 50,
    this.jerkAlerts = false,
    this.jerkLowpassHz = 6,
    this.debounceMs = 200,
    this.hysteresisFrac = 0.1,
    this.refractoryMs = 2000,
    this.repStartDeg = 15,
    this.repEndDeg = 10,
    this.repMinMs = 600,
    this.stillGyroDps = 6,
    this.stillMs = 400,
    this.twistRelaxTauS = 0.8,
    this.uprightDeg = 15,
    this.slipDeg = 8,
    this.slipMs = 2000,
    this.flexionEnabled = true,
    this.asymmetryEnabled = true,
    this.speedEnabled = true,
  });

  /// Allowed user ranges (S-01). Values outside are clamped.
  static const flexionRange = (15.0, 60.0);
  static const twistRange = (10.0, 30.0);
  static const lateralRange = (5.0, 20.0);
  static const speedRange = (30.0, 240.0);

  PipelineConfig withThresholds({
    double? flexion,
    double? twist,
    double? lateral,
    double? speed,
    bool? flexionEnabled,
    bool? asymmetryEnabled,
    bool? speedEnabled,
  }) {
    double c(double? v, double cur, (double, double) r) =>
        (v ?? cur).clamp(r.$1, r.$2).toDouble();
    return PipelineConfig(
      sampleRateHz: sampleRateHz,
      kp: kp,
      ki: ki,
      accelTrust: accelTrust,
      flexionThresholdDeg: c(flexion, flexionThresholdDeg, flexionRange),
      twistThresholdDeg: c(twist, twistThresholdDeg, twistRange),
      lateralThresholdDeg: c(lateral, lateralThresholdDeg, lateralRange),
      speedThresholdDps: c(speed, speedThresholdDps, speedRange),
      jerkThreshold: jerkThreshold,
      jerkAlerts: jerkAlerts,
      jerkLowpassHz: jerkLowpassHz,
      debounceMs: debounceMs,
      hysteresisFrac: hysteresisFrac,
      refractoryMs: refractoryMs,
      repStartDeg: repStartDeg,
      repEndDeg: repEndDeg,
      repMinMs: repMinMs,
      stillGyroDps: stillGyroDps,
      stillMs: stillMs,
      twistRelaxTauS: twistRelaxTauS,
      uprightDeg: uprightDeg,
      slipDeg: slipDeg,
      slipMs: slipMs,
      flexionEnabled: flexionEnabled ?? this.flexionEnabled,
      asymmetryEnabled: asymmetryEnabled ?? this.asymmetryEnabled,
      speedEnabled: speedEnabled ?? this.speedEnabled,
    );
  }

  Map<String, Object> thresholdsJson() => {
        'flexion': flexionThresholdDeg,
        'twist': twistThresholdDeg,
        'lateral': lateralThresholdDeg,
        'speed': speedThresholdDps,
      };
}
