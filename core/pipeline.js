/*
 * LiftRight core pipeline: deterministic dual-IMU lifting analysis.
 * No machine learning. Every output is a closed-form function of the inputs
 * and the config, so any alert can be traced back to raw samples.
 *
 * Sensors: THORAX (approx. T8 spinous process) and PELVIS (approx. S1).
 * Sensor frame after calibration: x = anterior (forward), y = left, z = up.
 * Units in: accel m/s^2 (specific force, reads +9.81 on z when upright), gyro rad/s.
 * Units out: degrees, deg/s, m/s^3.
 *
 * Plain script exposing a UMD-style export, so the same file runs in Node
 * (tests) and is inlined into the single-file PRD report (live scope).
 * Port target: Dart (Flutter client), see README.
 */
(function (root, factory) {
  if (typeof module === 'object' && module.exports) module.exports = factory();
  else root.LiftRightCore = factory();
})(typeof self !== 'undefined' ? self : this, function () {
  'use strict';

  const G = 9.80665;
  const RAD = 180 / Math.PI;

  const DEFAULT_CONFIG = Object.freeze({
    sampleRateHz: 100,
    // Mahony complementary filter gains (no magnetometer, by design).
    kp: 1.0,
    ki: 0.05,
    // Accel correction is skipped when |a| deviates from g by more than this
    // fraction (the sensor is accelerating, so gravity is not observable).
    accelTrust: 0.08,
    // CH1 Flexion: lumbar flexion = thorax pitch - pelvis pitch (deg).
    flexionThresholdDeg: 30,
    // CH2 Asymmetry: relative axial twist (deg) and lateral bend (deg).
    twistThresholdDeg: 15,
    lateralThresholdDeg: 10,
    // CH3 Speed: thorax sagittal angular velocity (deg/s). PROVISIONAL default;
    // the PRD requires per-site calibration from a pilot baseline.
    speedThresholdDps: 90,
    // Jerk is logged (smoothness) but does not alert by default.
    jerkThreshold: 50,
    jerkAlerts: false,
    jerkLowpassHz: 6,
    // Alert hygiene: debounce, hysteresis, per-channel refractory period.
    debounceMs: 200,
    hysteresisFrac: 0.1,
    refractoryMs: 2000,
    // Rep detection on trunk inclination (thorax pitch, deg).
    repStartDeg: 15,
    repEndDeg: 10,
    repMinMs: 600,
    // Twist drift control: when both sensors are still and the trunk is near
    // upright, twist relaxes to 0 with this time constant (neutral-stance
    // assumption, documented in PRD §3.4).
    stillGyroDps: 6,
    stillMs: 400,
    twistRelaxTauS: 0.8,
    uprightDeg: 15,
  });

  // ---------- small vector / quaternion helpers ----------
  const norm3 = (v) => Math.hypot(v[0], v[1], v[2]);
  const scale3 = (v, s) => [v[0] * s, v[1] * s, v[2] * s];
  const sub3 = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
  const dot3 = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
  const cross3 = (a, b) => [
    a[1] * b[2] - a[2] * b[1],
    a[2] * b[0] - a[0] * b[2],
    a[0] * b[1] - a[1] * b[0],
  ];
  const unit3 = (v) => { const n = norm3(v); return n > 0 ? scale3(v, 1 / n) : [0, 0, 0]; };

  function qmul(a, b) {
    return [
      a[0] * b[0] - a[1] * b[1] - a[2] * b[2] - a[3] * b[3],
      a[0] * b[1] + a[1] * b[0] + a[2] * b[3] - a[3] * b[2],
      a[0] * b[2] - a[1] * b[3] + a[2] * b[0] + a[3] * b[1],
      a[0] * b[3] + a[1] * b[2] - a[2] * b[1] + a[3] * b[0],
    ];
  }
  const qconj = (q) => [q[0], -q[1], -q[2], -q[3]];
  function qnorm(q) {
    const n = Math.hypot(q[0], q[1], q[2], q[3]);
    return [q[0] / n, q[1] / n, q[2] / n, q[3] / n];
  }
  function qFromAxisAngle(axis, angle) {
    const u = unit3(axis), s = Math.sin(angle / 2);
    return [Math.cos(angle / 2), u[0] * s, u[1] * s, u[2] * s];
  }
  /** Rotate vector v by unit quaternion q (q v q*). */
  function qrot(q, v) {
    const r = qmul(qmul(q, [0, v[0], v[1], v[2]]), qconj(q));
    return [r[1], r[2], r[3]];
  }
  /** World-up expressed in body frame for body->world quaternion q. */
  function upInBody(q) {
    const [w, x, y, z] = q;
    return [2 * (x * z - w * y), 2 * (y * z + w * x), w * w - x * x - y * y + z * z];
  }
  /** Sagittal pitch (+ = forward bend) and roll (+ = lean to the right). */
  function pitchRoll(q) {
    const up = upInBody(q);
    // pitch: rotation of body x toward -z(world); equals asin(-up_x)
    const pitch = Math.asin(Math.max(-1, Math.min(1, -up[0]))) * RAD;
    // roll: lateral tilt about body x; + = lean right (left side, body +y, rises)
    const roll = Math.atan2(up[1], up[2]) * RAD;
    return { pitch, roll };
  }

  // ---------- calibration ----------
  /**
   * Build a per-sensor calibration from recorded windows.
   * staticSamples: [{acc:[3], gyro:[3]}] while standing upright and still (>= 2 s).
   * bendSamples (optional): samples during a slow forward bend; resolves the
   * mounting rotation about the vertical axis, which gravity alone cannot.
   * Returns {bias:[3], mount:quat, quality:{...}} where corrected = mount * (raw - bias).
   */
  function calibrateSensor(staticSamples, bendSamples) {
    if (!staticSamples || staticSamples.length < 10) {
      throw new Error('calibration: need >= 10 static samples');
    }
    const n = staticSamples.length;
    let a = [0, 0, 0], g = [0, 0, 0];
    for (const s of staticSamples) {
      a = [a[0] + s.acc[0], a[1] + s.acc[1], a[2] + s.acc[2]];
      g = [g[0] + s.gyro[0], g[1] + s.gyro[1], g[2] + s.gyro[2]];
    }
    a = scale3(a, 1 / n);
    const bias = scale3(g, 1 / n);
    // Movement check: gyro variance during "static" must be small.
    let gyroVar = 0;
    for (const s of staticSamples) { const d = sub3(s.gyro, bias); gyroVar += dot3(d, d); }
    gyroVar /= n;
    const accMag = norm3(a);
    // Tilt alignment: rotate measured gravity onto +z.
    const au = unit3(a);
    const axis = cross3(au, [0, 0, 1]);
    const angle = Math.acos(Math.max(-1, Math.min(1, au[2])));
    let mount = norm3(axis) < 1e-9 ? [1, 0, 0, 0] : qFromAxisAngle(axis, angle);

    // Heading alignment from a forward bend: the mean bend rotation axis must be +y.
    let headingResolved = false;
    if (bendSamples && bendSamples.length >= 10) {
      let w = [0, 0, 0];
      for (const s of bendSamples) {
        const c = qrot(mount, sub3(s.gyro, bias));
        w = [w[0] + c[0], w[1] + c[1], w[2] + c[2]];
      }
      const h = [w[0], w[1], 0];
      if (norm3(h) > 1e-3) {
        // Forward bend (x toward -z) is positive rotation about +y.
        const yaw = Math.atan2(h[1], h[0]) - Math.PI / 2; // current angle of axis vs +y
        mount = qmul(qFromAxisAngle([0, 0, 1], -yaw), mount);
        headingResolved = true;
      }
    }
    const quality = {
      accelMagnitudeError: Math.abs(accMag - G) / G,
      gyroNoiseDps: Math.sqrt(gyroVar) * RAD,
      mountTiltDeg: angle * RAD,
      headingResolved,
    };
    quality.ok = quality.accelMagnitudeError < 0.05 && quality.gyroNoiseDps < 3;
    return { bias, mount, quality };
  }

  function applyCal(cal, s) {
    if (!cal) return s;
    return { acc: qrot(cal.mount, s.acc), gyro: qrot(cal.mount, sub3(s.gyro, cal.bias)) };
  }

  // ---------- orientation filter (Mahony, 6-axis) ----------
  function createOrientationFilter(cfg) {
    let q = [1, 0, 0, 0];
    let integ = [0, 0, 0];
    let initialised = false;
    return {
      get q() { return q; },
      update(acc, gyro, dt) {
        const am = norm3(acc);
        if (!initialised && am > 0) {
          // Initialise directly from gravity to avoid a slow start-up transient.
          const au = scale3(acc, 1 / am);
          const axis = cross3(au, [0, 0, 1]);
          const ang = Math.acos(Math.max(-1, Math.min(1, au[2])));
          // body->world q maps the measured up-vector onto world +z.
          q = norm3(axis) < 1e-9 ? [1, 0, 0, 0] : qFromAxisAngle(axis, ang);
          initialised = true;
        }
        let gx = gyro[0], gy = gyro[1], gz = gyro[2];
        if (am > 0 && Math.abs(am - G) / G < cfg.accelTrust) {
          const a = scale3(acc, 1 / am);
          const v = upInBody(q);
          const e = cross3(a, v);
          integ = [integ[0] + cfg.ki * e[0] * dt, integ[1] + cfg.ki * e[1] * dt, integ[2] + cfg.ki * e[2] * dt];
          gx += cfg.kp * e[0] + integ[0];
          gy += cfg.kp * e[1] + integ[1];
          gz += cfg.kp * e[2] + integ[2];
        }
        const dq = qmul(q, [0, gx, gy, gz]);
        q = qnorm([q[0] + 0.5 * dq[0] * dt, q[1] + 0.5 * dq[1] * dt, q[2] + 0.5 * dq[2] * dt, q[3] + 0.5 * dq[3] * dt]);
        return q;
      },
    };
  }

  // ---------- 2nd-order Butterworth low-pass (bilinear) ----------
  function createLowpass(fc, fs) {
    const k = Math.tan(Math.PI * fc / fs), k2 = k * k, r = Math.SQRT2;
    const a0 = 1 + r * k + k2;
    const b0 = k2 / a0, b1 = 2 * k2 / a0, b2 = k2 / a0;
    const a1 = 2 * (k2 - 1) / a0, a2 = (1 - r * k + k2) / a0;
    let x1 = null, x2, y1, y2;
    return (x) => {
      if (x1 === null) { x1 = x2 = y1 = y2 = x; return x; }
      const y = b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2;
      x2 = x1; x1 = x; y2 = y1; y1 = y;
      return y;
    };
  }

  // ---------- threshold channel with debounce + hysteresis + refractory ----------
  function createChannel(name, threshold, cfg) {
    let aboveSince = null, active = false, lastFired = -Infinity;
    return {
      name,
      update(value, tMs) {
        const v = Math.abs(value);
        let fired = false;
        if (!active) {
          if (v > threshold) {
            if (aboveSince === null) aboveSince = tMs;
            if (tMs - aboveSince >= cfg.debounceMs) {
              active = true;
              if (tMs - lastFired >= cfg.refractoryMs) { fired = true; lastFired = tMs; }
            }
          } else aboveSince = null;
        } else if (v < threshold * (1 - cfg.hysteresisFrac)) {
          active = false; aboveSince = null;
        }
        return { active, fired };
      },
    };
  }

  // ---------- full pipeline ----------
  function createPipeline(userConfig, calibration) {
    const cfg = Object.assign({}, DEFAULT_CONFIG, userConfig || {});
    const dt = 1 / cfg.sampleRateHz;
    const fThor = createOrientationFilter(cfg);
    const fPelv = createOrientationFilter(cfg);
    const cal = calibration || {};
    const lpAcc = [0, 1, 2].map(() => createLowpass(cfg.jerkLowpassHz, cfg.sampleRateHz));
    const lpJerk = createLowpass(cfg.jerkLowpassHz, cfg.sampleRateHz);
    let prevAccF = null;
    let twist = 0;
    let stillSince = null;
    let tMs = 0;

    const chFlex = createChannel('flexion', cfg.flexionThresholdDeg, cfg);
    const chTwist = createChannel('twist', cfg.twistThresholdDeg, cfg);
    const chLat = createChannel('lateral', cfg.lateralThresholdDeg, cfg);
    const chSpeed = createChannel('speed', cfg.speedThresholdDps, cfg);
    const chJerk = createChannel('jerk', cfg.jerkThreshold, cfg);

    // rep state
    let inRep = false, repStart = 0, repPeak = null, repCount = 0, repFlags = new Set();
    const exposure = { neutral: 0, moderate: 0, awkward: 0 }; // ISO 11226-style bands, seconds

    function push(thoraxRaw, pelvisRaw) {
      tMs += dt * 1000;
      const th = applyCal(cal.thorax, thoraxRaw);
      const pv = applyCal(cal.pelvis, pelvisRaw);
      const qt = fThor.update(th.acc, th.gyro, dt);
      const qp = fPelv.update(pv.acc, pv.gyro, dt);
      const pt = pitchRoll(qt), pp = pitchRoll(qp);

      const inclination = pt.pitch;               // thorax vs gravity
      const flexion = pt.pitch - pp.pitch;          // lumbar (thoraco-pelvic) flexion
      const lateral = pt.roll - pp.roll;            // thoraco-pelvic lateral bend

      // Axial twist: integrate difference of world-vertical angular rates.
      const yawRateT = dot3(upInBody(qt), th.gyro);
      const yawRateP = dot3(upInBody(qp), pv.gyro);
      twist += (yawRateT - yawRateP) * dt * RAD;
      const still = norm3(th.gyro) * RAD < cfg.stillGyroDps && norm3(pv.gyro) * RAD < cfg.stillGyroDps;
      if (still && Math.abs(inclination) < cfg.uprightDeg) {
        if (stillSince === null) stillSince = tMs;
        if (tMs - stillSince >= cfg.stillMs) twist *= Math.exp(-dt / cfg.twistRelaxTauS);
      } else stillSince = null;

      // CH3: sagittal angular velocity of thorax, taken directly from the gyro
      // (rotation about body y); no numerical differentiation needed.
      const speed = th.gyro[1] * RAD;

      // Jerk: derivative of low-passed thorax acceleration, then smoothed.
      const accF = [lpAcc[0](th.acc[0]), lpAcc[1](th.acc[1]), lpAcc[2](th.acc[2])];
      let jerk = 0;
      if (prevAccF) jerk = lpJerk(norm3(sub3(accF, prevAccF)) / dt);
      prevAccF = accF;

      const absInc = Math.abs(inclination);
      if (inclination < 0 || absInc > 60) exposure.awkward += dt;
      else if (absInc > 20) exposure.moderate += dt;
      else exposure.neutral += dt;

      const alerts = [];
      const s1 = chFlex.update(flexion, tMs); if (s1.fired) alerts.push('flexion');
      const s2a = chTwist.update(twist, tMs); if (s2a.fired) alerts.push('twist');
      const s2b = chLat.update(lateral, tMs); if (s2b.fired) alerts.push('lateral');
      // Speed alerts only on the way down/up under load-relevant posture (inclination > repStart)
      const s3 = chSpeed.update(absInc > cfg.repStartDeg ? speed : 0, tMs); if (s3.fired) alerts.push('speed');
      const s4 = chJerk.update(jerk, tMs); if (s4.fired && cfg.jerkAlerts) alerts.push('jerk');

      // Rep detection: excursion upright -> bent (> start) -> upright (< end).
      let rep = null;
      if (!inRep && inclination > cfg.repStartDeg) {
        inRep = true; repStart = tMs; repFlags = new Set();
        repPeak = { inclination: 0, flexion: 0, twist: 0, lateral: 0, speed: 0, jerk: 0 };
      }
      if (inRep) {
        repPeak.inclination = Math.max(repPeak.inclination, inclination);
        repPeak.flexion = Math.max(repPeak.flexion, flexion);
        repPeak.twist = Math.max(repPeak.twist, Math.abs(twist));
        repPeak.lateral = Math.max(repPeak.lateral, Math.abs(lateral));
        repPeak.speed = Math.max(repPeak.speed, Math.abs(speed));
        repPeak.jerk = Math.max(repPeak.jerk, jerk);
        if (s1.active) repFlags.add('flexion');
        if (s2a.active) repFlags.add('twist');
        if (s2b.active) repFlags.add('lateral');
        if (s3.active) repFlags.add('speed');
        if (inclination < cfg.repEndDeg) {
          const duration = tMs - repStart;
          inRep = false;
          if (duration >= cfg.repMinMs) {
            repCount += 1;
            rep = { index: repCount, startMs: repStart, durationMs: duration, peak: repPeak, flags: [...repFlags] };
          }
        }
      }

      return {
        tMs, inclination, flexion, lateral, twist, speed, jerk,
        active: { flexion: s1.active, twist: s2a.active, lateral: s2b.active, speed: s3.active, jerk: s4.active },
        alerts, rep, repCount,
      };
    }

    return { push, config: cfg, get exposure() { return Object.assign({}, exposure); } };
  }

  /** NIOSH Revised Lifting Equation (metric). Load must be entered by the user; IMUs cannot measure it. */
  function nioshRWL({ H, V, D, A, FM = 1, CM = 1 }) {
    const LC = 23; // kg
    const Hc = Math.max(25, H);
    const HM = Hc > 63 ? 0 : 25 / Hc;
    const VM = V > 175 ? 0 : 1 - 0.003 * Math.abs(V - 75);
    const DM = D > 175 ? 0 : 0.82 + 4.5 / Math.max(25, D);
    const AM = A > 135 ? 0 : 1 - 0.0032 * A;
    const RWL = LC * HM * VM * Math.min(1, DM) * AM * FM * CM;
    return { RWL, HM, VM, DM: Math.min(1, DM), AM };
  }

  return {
    G, RAD, DEFAULT_CONFIG,
    calibrateSensor, createPipeline, createOrientationFilter, createLowpass, nioshRWL,
    _q: { qmul, qconj, qnorm, qrot, qFromAxisAngle, upInBody, pitchRoll },
  };
});
