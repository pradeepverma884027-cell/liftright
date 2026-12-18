/*
 * Synthetic dual-IMU generator for tests and the report's live scope.
 * Produces body-frame accel (specific force) and gyro for thorax and pelvis
 * from a scripted lift trajectory, with seeded noise, gyro bias and optional
 * mounting misalignment. Deterministic for a given seed.
 */
(function (root, factory) {
  if (typeof module === 'object' && module.exports) module.exports = factory(require('./pipeline.js'));
  else root.LiftRightSynth = factory(root.LiftRightCore);
})(typeof self !== 'undefined' ? self : this, function (core) {
  'use strict';
  const { G } = core;
  const { qmul, qconj, qnorm, qrot, qFromAxisAngle } = core._q;
  const DEG = Math.PI / 180;

  function rng(seed) {
    let s = seed >>> 0 || 1;
    const u = () => { s ^= s << 13; s >>>= 0; s ^= s >>> 17; s ^= s << 5; s >>>= 0; return s / 4294967296; };
    return () => { // standard normal (Box-Muller)
      const a = Math.max(u(), 1e-12), b = u();
      return Math.sqrt(-2 * Math.log(a)) * Math.cos(2 * Math.PI * b);
    };
  }

  /** ZYX: yaw(z) * pitch(y) * roll(x), angles in degrees. */
  function eulerQ(yaw, pitch, roll) {
    return qmul(qmul(qFromAxisAngle([0, 0, 1], yaw * DEG), qFromAxisAngle([0, 1, 0], pitch * DEG)),
      qFromAxisAngle([1, 0, 0], roll * DEG));
  }

  // 0 -> 1 smooth ramp
  const ease = (x) => x <= 0 ? 0 : x >= 1 ? 1 : 0.5 - 0.5 * Math.cos(Math.PI * x);

  /**
   * A lift script: list of segments. Each lift = descend, hold, ascend, rest.
   * lift: {thoraxPeak, pelvisPeak, twistPeak, lateralPeak, descendS, holdS, ascendS, restS}
   * Returns a function t -> {thorax:{yaw,pitch,roll}, pelvis:{...}} and total duration.
   */
  function script(lifts, leadS = 2) {
    const segs = [];
    let t = leadS;
    for (const L of lifts) {
      const l = Object.assign({ thoraxPeak: 60, pelvisPeak: 30, twistPeak: 0, lateralPeak: 0,
        descendS: 1.2, holdS: 0.5, ascendS: 1.2, restS: 1.5 }, L);
      segs.push({ t0: t, l });
      t += l.descendS + l.holdS + l.ascendS + l.restS;
    }
    const total = t;
    function at(time) {
      let k = 0, seg = null;
      for (const s of segs) if (time >= s.t0) seg = s;
      if (seg) {
        const l = seg.l, x = time - seg.t0;
        if (x < l.descendS) k = ease(x / l.descendS);
        else if (x < l.descendS + l.holdS) k = 1;
        else if (x < l.descendS + l.holdS + l.ascendS) k = 1 - ease((x - l.descendS - l.holdS) / l.ascendS);
        else k = 0;
        return {
          thorax: { yaw: k * l.twistPeak, pitch: k * l.thoraxPeak, roll: k * l.lateralPeak },
          pelvis: { yaw: 0, pitch: k * l.pelvisPeak, roll: 0 },
        };
      }
      return { thorax: { yaw: 0, pitch: 0, roll: 0 }, pelvis: { yaw: 0, pitch: 0, roll: 0 } };
    }
    return { at, total };
  }

  /**
   * Generate samples at fs for duration seconds from pose function.
   * opts: {seed, gyroNoise (rad/s), accNoise (m/s^2), thoraxBias [3], pelvisBias [3],
   *        thoraxMount [yaw,pitch,roll deg], pelvisMount [...]}
   * Mount: rotation from body-anatomical frame to sensor frame (sensor reads R_m^T * v).
   */
  function generate(poseAt, duration, fs = 100, opts = {}) {
    const n = rng(opts.seed || 7);
    const gN = opts.gyroNoise ?? 0.005, aN = opts.accNoise ?? 0.04;
    const bT = opts.thoraxBias || [0, 0, 0], bP = opts.pelvisBias || [0, 0, 0];
    const mT = opts.thoraxMount ? eulerQ(...opts.thoraxMount) : [1, 0, 0, 0];
    const mP = opts.pelvisMount ? eulerQ(...opts.pelvisMount) : [1, 0, 0, 0];
    const dt = 1 / fs, h = 1e-3;
    const rThor = [0, 0, 0.45], rPelv = [0, 0, 0.1]; // sensor positions from hip joint (m)

    const qOf = (time, seg) => { const p = poseAt(time)[seg]; return eulerQ(p.yaw, p.pitch, p.roll); };
    const pos = (time, seg) => qrot(qOf(time, seg), seg === 'thorax' ? rThor : rPelv);

    function sensor(time, seg, mount, bias) {
      const q0 = qOf(time, seg), q1 = qOf(time + h, seg);
      const dq = qnorm(qmul(qconj(q0), q1));
      const ang = 2 * Math.atan2(Math.hypot(dq[1], dq[2], dq[3]), dq[0]);
      const s = Math.hypot(dq[1], dq[2], dq[3]);
      const wBody = s < 1e-12 ? [0, 0, 0] : [dq[1] / s * ang / h, dq[2] / s * ang / h, dq[3] / s * ang / h];
      const pm = pos(time - h, seg), p0 = pos(time, seg), pp = pos(time + h, seg);
      const aW = [0, 1, 2].map((i) => (pp[i] - 2 * p0[i] + pm[i]) / (h * h));
      const fW = [aW[0], aW[1], aW[2] + G];
      const fBody = qrot(qconj(q0), fW);
      // to sensor frame
      const mi = qconj(mount);
      const acc = qrot(mi, fBody).map((v) => v + aN * n());
      const gyro = qrot(mi, wBody).map((v, i) => v + bias[i] + gN * n());
      return { acc, gyro };
    }

    const out = [];
    const N = Math.round(duration * fs);
    for (let i = 0; i < N; i++) {
      const t = i * dt;
      out.push({ t, thorax: sensor(t, 'thorax', mT, bT), pelvis: sensor(t, 'pelvis', mP, bP), truth: poseAt(t) });
    }
    return out;
  }

  /** Convenience: a calibration recording (static stand + slow forward bend). */
  function calibrationRecording(opts = {}) {
    const fs = 100;
    const staticS = 3, bendS = 2.5;
    const pose = (t) => {
      const k = t < staticS ? 0 : ease((t - staticS) / bendS) * (t < staticS + bendS ? 1 : 1);
      return { thorax: { yaw: 0, pitch: 40 * k, roll: 0 }, pelvis: { yaw: 0, pitch: 25 * k, roll: 0 } };
    };
    const s = generate(pose, staticS + bendS, fs, opts);
    return { static: s.slice(0, staticS * fs), bend: s.slice(staticS * fs + 20, (staticS + bendS) * fs - 20) };
  }

  return { rng, eulerQ, script, generate, calibrationRecording, ease };
});
