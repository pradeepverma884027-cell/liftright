# LiftRight

Real-time lifting form coach: two IMUs (thorax T8, pelvis S1), deterministic signal processing, no ML.

## What's here

| Path | What |
|---|---|
| `dist/LiftRight_PRD_v1.1.html` | **PRD v1.1** as a single-file web report with a live scope running the real pipeline. |
| `core/` | JavaScript reference pipeline (`pipeline.js`), synthetic dual-IMU generator (`synth.js`) and 13 bench tests (Tier 1). |
| `packages/liftright_core/` | **Dart port** of the pipeline used by the app: calibration, Mahony filter, channels, alerts, reps, ISO 11226 exposure, NIOSH RWL, slip detection, 10 s ring buffer, session summary, BLE protocol codec and stream pairer. 23 tests. |
| `liftright/liftright_server/` | **Serverpod backend**: email sign-in, idempotent session upload, sharing with a coach or clinician, teams with k ≥ 5 aggregates, export, delete-all, retention. 17 integration tests. |
| `liftright/liftright_flutter/` | **Flutter app**: onboarding with consent, pairing (BLE or built-in simulator), calibration wizard, live scope with haptic cues, rep summary and PDF/JSON export, history, NIOSH calculator, settings, optional account and sync. 13 tests. |
| `firmware/` | **Sensor firmware** for the XIAO nRF52840 Sense, plus host-tested protocol code shared through a golden packet with the Dart decoder. |
| `validation/` | **Tier 2 analysis tool**: repeated-measures Bland–Altman, RMSE, ICC(2,1) and rep F1 against the PRD acceptance criteria. 11 tests. |
| `report/` | Report template and build script. |

## Running

```bash
scripts/test_all.sh                    # every suite (SKIP_SERVER=1 to skip the Postgres-backed one)
npm run build                          # regenerate the PRD report
cd liftright/liftright_flutter && flutter run      # app; Pair → "Simulated sensors" works without hardware
cd liftright/liftright_server && docker compose up -d && dart bin/main.dart --apply-migrations   # backend
```

The app works fully offline: the backend is only needed for sign-in, sync, sharing and teams.

## Key changes from v1.0 (full register in PRD §01)

- **G1:** Repositioned as an exposure coach, not injury prevention. The flexion → back pain link is contested (Saraceni 2020).
- **G4:** No magnetometer. Twist is gyro-integrated relative rotation, re-zeroed during still upright stance. Honest accuracy targets: twist ±5°, side ±3°.
- **G5:** CH3 is now trunk angular velocity, read directly from the gyro. Jerk is logged only.
- **G6:** Alert hygiene added, and the field pilot uses an A-B-A design with quiet mode.
- **G8/G9:** Privacy and security threat model. Raw IMU data stays on the device, employer views require k ≥ 5, and every endpoint checks authorization.

## Status: what is and isn't verified

| Part | Verified here | Not verified |
|---|---|---|
| Pipeline (JS and Dart) | Synthetic bench tests, JS/Dart behaviour matches | Real human motion (Tier 2) |
| Backend | Integration tests against real Postgres: authorization (IDOR), idempotency, rate limits, k ≥ 5, retention, delete-all | Load testing, production deployment, email delivery |
| App | Widget tests of the full simulated flow; `flutter build web` | Android/iOS builds and real BLE, haptics and the background service on devices |
| Firmware | Protocol logic in host tests with sanitizers; compiles for the XIAO nRF52840 Sense (15 % flash, 7 % RAM) | Not flashed or run on a board; signed OTA not done |
| Validation | Statistics checked against textbook values; synthetic study | No real study run. Tier 2 and Tier 3 need participants and a mocap lab. |

## Next steps

1. Flash the firmware to two boards, then work through the bring-up checklist in `firmware/README.md`.
2. Build and run the app on Android and iOS hardware with two sensors.
3. Run Tier 2 (n ≥ 20, optical mocap) and analyse it with `validation/tier2_analysis.py`. Adjust thresholds only from that data.
4. Before a field pilot: signed OTA, BLE passkey pairing, production secrets and hosting for the backend.
