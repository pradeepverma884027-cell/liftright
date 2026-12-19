import 'dart:math' as math;

/// NIOSH Revised Lifting Equation (metric). Load is user-entered (a camera cannot
/// weigh it). [asymmetryDeg] can come from the measured peak twist.
class NioshResult {
  final double rwl, hm, vm, dm, am, fm, cm;
  final double? liftingIndex;
  const NioshResult(this.rwl, this.hm, this.vm, this.dm, this.am, this.fm,
      this.cm, this.liftingIndex);

  /// PRD copy rule: never "safe"/"unsafe".
  String get label {
    final li = liftingIndex;
    if (li == null) return 'Enter a load to estimate the Lifting Index';
    if (li <= 1) {
      return 'Lifting Index ${li.toStringAsFixed(2)}: at or below the NIOSH reference';
    }
    if (li <= 3) {
      return 'Lifting Index ${li.toStringAsFixed(2)}: elevated exposure';
    }
    return 'Lifting Index ${li.toStringAsFixed(2)}: high exposure';
  }
}

NioshResult nioshRwl({
  required double hCm,
  required double vCm,
  required double dCm,
  required double asymmetryDeg,
  double fm = 1,
  double cm = 1,
  double? loadKg,
}) {
  const lc = 23.0;
  final hc = math.max(25.0, hCm);
  final hm = hc > 63 ? 0.0 : 25 / hc;
  final vm = vCm > 175 ? 0.0 : 1 - 0.003 * (vCm - 75).abs();
  final dm = dCm > 175 ? 0.0 : math.min(1.0, 0.82 + 4.5 / math.max(25.0, dCm));
  final a = asymmetryDeg.abs();
  final am = a > 135 ? 0.0 : 1 - 0.0032 * a;
  final rwl = lc * hm * vm * dm * am * fm * cm;
  final li = loadKg == null ? null : (rwl > 0 ? loadKg / rwl : double.infinity);
  return NioshResult(rwl, hm, vm, dm, am, fm, cm, li);
}
