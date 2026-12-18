# LiftRight

Real-time lifting form coach: two IMUs (thorax T8, pelvis S1), deterministic signal processing, no ML.

## What's here

| Path | What |
|---|---|
| `dist/LiftRight_PRD_v1.1.html` | **The PRD v1.1** as a single-file web report (oscilloscope workbench design), with a live scope running the real pipeline. Open it in a browser. |
| `core/pipeline.js` | Reference implementation of the signal pipeline: calibration, 6-axis Mahony filter (no magnetometer), CH1 flexion, CH2 twist and lateral bend, CH3 speed, jerk logging, alert debounce, hysteresis and refractory period, rep detection, ISO 11226 exposure bands, NIOSH RWL. No dependencies. |
| `core/synth.js` | Physics-based synthetic dual-IMU generator with noise, gyro bias, and mounting misalignment. Used by the tests and the live scope. |
| `core/test/pipeline.test.js` | 13 bench tests (Tier 1 validation, PRD §11). |
| `report/` | Report template and build script. The build inlines `core/*.js` into the HTML. |

```bash
npm test        # 13 bench tests
npm run build   # regenerate dist/LiftRight_PRD_v1.1.html
```

## Key changes from v1.0 (full register in PRD §01)

- **G1:** Repositioned as an exposure coach, not injury prevention. The flexion → back pain link is contested (Saraceni 2020).
- **G4:** No magnetometer. Twist is gyro-integrated relative rotation, re-zeroed during still upright stance. Honest accuracy targets: twist ±5°, side ±3°.
- **G5:** CH3 is now trunk angular velocity, read directly from the gyro. Jerk is logged only.
- **G6:** Alert hygiene added, and the field pilot uses an A-B-A design with quiet mode.
- **G8/G9:** Privacy and security threat model. Raw IMU data stays on the device, employer views require k ≥ 5, and every endpoint checks authorization.

## Next build steps

1. Port `core/pipeline.js` to a Dart package (`liftright_core`) and port the tests with it. The code is plain math with no platform calls, so it maps one-to-one.
2. Flutter app: BLE pairing and role assignment (F-01), calibration wizard (F-02), live screen (F-03 to F-05).
3. Serverpod: auth (B-01), idempotent summary upload (B-02), and per-endpoint authorization tests (B-03).
4. Tier 2 lab validation against optical motion capture.
