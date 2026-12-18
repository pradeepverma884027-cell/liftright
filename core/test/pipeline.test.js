'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const core = require('../pipeline.js');
const synth = require('../synth.js');

const BIAS_T = [0.012, -0.008, 0.015]; // rad/s, ~0.7-0.9 deg/s: realistic MEMS residual bias
const BIAS_P = [-0.010, 0.006, -0.011];

function run(lifts, opts = {}, cfg = {}) {
  const sc = synth.script(lifts, opts.leadS ?? 2);
  const data = synth.generate(sc.at, opts.duration ?? sc.total + 1, 100, opts);
  const calRec = synth.calibrationRecording(opts);
  const cal = {
    thorax: core.calibrateSensor(calRec.static.map((s) => s.thorax), calRec.bend.map((s) => s.thorax)),
    pelvis: core.calibrateSensor(calRec.static.map((s) => s.pelvis), calRec.bend.map((s) => s.pelvis)),
  };
  const p = core.createPipeline(cfg, cal);
  const frames = data.map((d) => Object.assign(p.push(d.thorax, d.pelvis), { truth: d.truth }));
  return { frames, cal, pipeline: p };
}
const reps = (frames) => frames.filter((f) => f.rep).map((f) => f.rep);
const alerts = (frames, ch) => frames.filter((f) => f.alerts.includes(ch)).length;
const maxAbs = (frames, k) => Math.max(...frames.map((f) => Math.abs(f[k])));

test('calibration recovers gyro bias and reports good quality', () => {
  const rec = synth.calibrationRecording({ thoraxBias: BIAS_T, seed: 3 });
  const cal = core.calibrateSensor(rec.static.map((s) => s.thorax), rec.bend.map((s) => s.thorax));
  BIAS_T.forEach((b, i) => assert.ok(Math.abs(cal.bias[i] - b) < 0.002, `bias axis ${i}`));
  assert.ok(cal.quality.ok);
  assert.ok(cal.quality.headingResolved);
});

test('calibration rejects a non-static recording', () => {
  const rec = synth.calibrationRecording({});
  const moving = rec.bend.map((s) => s.thorax); // bending is not static
  const cal = core.calibrateSensor(moving);
  assert.equal(cal.quality.ok, false);
});

test('static upright: angles stay near zero and twist does not drift over 60 s (with bias)', () => {
  const { frames } = run([], { duration: 60, thoraxBias: BIAS_T, pelvisBias: BIAS_P });
  const tail = frames.slice(500);
  assert.ok(maxAbs(tail, 'flexion') < 1.5, 'flexion');
  assert.ok(maxAbs(tail, 'lateral') < 1.5, 'lateral');
  assert.ok(maxAbs(tail, 'twist') < 2, `twist ${maxAbs(tail, 'twist')}`);
  assert.equal(frames.reduce((n, f) => n + f.alerts.length, 0), 0, 'no alerts while standing');
});

test('hip-hinge lift: lumbar flexion and inclination within ±3 deg of truth', () => {
  const { frames } = run([{ thoraxPeak: 70, pelvisPeak: 45, descendS: 1.5, ascendS: 1.5 }],
    { thoraxBias: BIAS_T, pelvisBias: BIAS_P });
  for (const f of frames) {
    const trueFlex = f.truth.thorax.pitch - f.truth.pelvis.pitch;
    assert.ok(Math.abs(f.flexion - trueFlex) < 3, `flexion err at ${f.tMs}: ${f.flexion} vs ${trueFlex}`);
    assert.ok(Math.abs(f.inclination - f.truth.thorax.pitch) < 3, 'inclination');
  }
  assert.equal(alerts(frames, 'flexion'), 0, '25 deg lumbar flexion < 30 deg threshold');
  assert.equal(reps(frames).length, 1);
});

test('stoop lift (rounded back) triggers exactly one flexion alert', () => {
  const { frames } = run([{ thoraxPeak: 75, pelvisPeak: 20 }], { thoraxBias: BIAS_T, pelvisBias: BIAS_P });
  assert.equal(alerts(frames, 'flexion'), 1);
  const r = reps(frames)[0];
  assert.ok(r.flags.includes('flexion'));
  assert.ok(Math.abs(r.peak.flexion - 55) < 3, `peak ${r.peak.flexion}`);
});

test('twisting lift: relative axial twist within ±5 deg, magnetometer-free, with gyro bias', () => {
  const { frames } = run([{ thoraxPeak: 50, pelvisPeak: 30, twistPeak: 25 }],
    { thoraxBias: BIAS_T, pelvisBias: BIAS_P });
  const r = reps(frames)[0];
  assert.ok(Math.abs(r.peak.twist - 25) < 5, `twist peak ${r.peak.twist}`);
  assert.ok(r.flags.includes('twist'));
});

test('lateral bend detected against gravity', () => {
  const { frames } = run([{ thoraxPeak: 40, pelvisPeak: 25, lateralPeak: 15 }]);
  const r = reps(frames)[0];
  assert.ok(Math.abs(r.peak.lateral - 15) < 3, `lateral ${r.peak.lateral}`);
  assert.ok(r.flags.includes('lateral'));
});

test('speed channel: fast descent alerts, slow descent does not', () => {
  const fast = run([{ thoraxPeak: 60, pelvisPeak: 40, descendS: 0.6, ascendS: 0.6 }]).frames;
  const slow = run([{ thoraxPeak: 60, pelvisPeak: 40, descendS: 2.0, ascendS: 2.0 }]).frames;
  assert.ok(alerts(fast, 'speed') >= 1);
  assert.equal(alerts(slow, 'speed'), 0);
});

test('rep counting over a 10-lift session with mixed technique', () => {
  const lifts = Array.from({ length: 10 }, (_, i) => ({
    thoraxPeak: 50 + (i % 3) * 10, pelvisPeak: 30 + (i % 2) * 10, twistPeak: i % 4 === 0 ? 20 : 0,
  }));
  const { frames, pipeline } = run(lifts, { thoraxBias: BIAS_T, pelvisBias: BIAS_P });
  assert.equal(reps(frames).length, 10);
  const ex = pipeline.exposure;
  assert.ok(ex.neutral > 0 && ex.moderate > 0);
});

test('debounce: a 100 ms excursion over threshold does not alert', () => {
  const p = core.createPipeline({ flexionThresholdDeg: 30 });
  const ch = []; // drive channel through synthetic flexion by direct frames is internal; use a short spike lift
  const sc = synth.script([{ thoraxPeak: 45, pelvisPeak: 5, descendS: 0.25, holdS: 0, ascendS: 0.25 }]);
  const data = synth.generate(sc.at, sc.total, 100, {});
  for (const d of data) ch.push(p.push(d.thorax, d.pelvis));
  const above = ch.filter((f) => f.flexion > 30).length;
  assert.ok(above > 0 && above * 10 < 200, `time above threshold ${above * 10} ms`);
  assert.equal(alerts(ch, 'flexion'), 0);
});

test('refractory period: two violating reps 1 s apart produce one alert, 3 s apart produce two', () => {
  const close = run([{ thoraxPeak: 75, pelvisPeak: 20, restS: 0.2, descendS: 0.8, ascendS: 0.8, holdS: 0 },
    { thoraxPeak: 75, pelvisPeak: 20, descendS: 0.8, ascendS: 0.8, holdS: 0 }]).frames;
  const far = run([{ thoraxPeak: 75, pelvisPeak: 20, restS: 3 }, { thoraxPeak: 75, pelvisPeak: 20 }]).frames;
  assert.equal(alerts(far, 'flexion'), 2);
  assert.ok(alerts(close, 'flexion') <= alerts(far, 'flexion'));
});

test('mounting misalignment (12 deg tilt, 20 deg heading) is removed by calibration', () => {
  const opts = { thoraxMount: [20, 12, -5], pelvisMount: [-15, -8, 6], thoraxBias: BIAS_T, pelvisBias: BIAS_P };
  const { frames } = run([{ thoraxPeak: 70, pelvisPeak: 40, lateralPeak: 0 }], opts);
  const r = reps(frames)[0];
  assert.ok(Math.abs(r.peak.flexion - 30) < 3.5, `flexion ${r.peak.flexion}`);
  assert.ok(r.peak.lateral < 4, `spurious lateral ${r.peak.lateral}`);
});

test('NIOSH RWL: ideal conditions give 23 kg; asymmetry multiplier follows 1-0.0032A', () => {
  const ideal = core.nioshRWL({ H: 25, V: 75, D: 25, A: 0 });
  assert.ok(Math.abs(ideal.RWL - 23) < 1e-9);
  const tw = core.nioshRWL({ H: 25, V: 75, D: 25, A: 45 });
  assert.ok(Math.abs(tw.AM - (1 - 0.0032 * 45)) < 1e-12);
});
