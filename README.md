# LiftRight

Real-time lifting form coach that runs on a phone and needs no other hardware. The phone camera watches the lifter, an on-device pose model (ML Kit) finds the joints, and deterministic geometry turns those keypoints into forward bend, stooping, twist, side bend and bending speed, with spoken cues.

## What's here

| Path | What |
|---|---|
| `dist/LiftRight_PRD_v2.0.html` | **PRD v2.0** as a single-file web report, with a replay scope showing the real Dart pipeline's output on synthetic camera keypoints. |
| `packages/liftright_core/` | **Pose pipeline** (pure Dart, used by the app): calibration from a standing pose (side/front view, facing, phone roll), One-Euro filtering, channels, cue hygiene, reps, tracking loss, ISO 11226 exposure, NIOSH RWL, 10 s keypoint ring buffer, session summary, and a synthetic 3-D pose generator. 30 tests. `tool/export_demo.dart` exports the report's replay data. |
| `liftright/liftright_server/` | **Serverpod backend**: email sign-in, idempotent session upload (summaries only), sharing with a coach or clinician, teams with k ≥ 5 aggregates, export, delete-all, retention. 18 integration tests. |
| `liftright/liftright_flutter/` | **Flutter app**: onboarding with consent, camera setup with skeleton preview and calibration, live screen with spoken cues, rep summary and PDF/JSON export, history, NIOSH calculator, settings, optional account and sync. A demo mode (simulated keypoints) runs the whole flow without a camera. 18 tests. |
| `validation/` | **Tier 2 analysis tool**: repeated-measures Bland–Altman, RMSE, ICC(2,1) and rep F1 against the PRD's camera-vs-mocap acceptance criteria. 11 tests. |
| `report/` | Report template, exported demo sessions and build script. |

## Running

```bash
scripts/test_all.sh                    # every suite (SKIP_SERVER=1 to skip the Postgres-backed one)
npm run demo-data && npm run build     # regenerate the replay data and the PRD report
cd liftright/liftright_flutter && flutter run      # app; Settings → Demo mode works without a camera
cd liftright/liftright_server && docker compose up -d && dart bin/main.dart --apply-migrations   # backend
```

The app works fully offline: the backend is only needed for sign-in, sync, sharing and teams. Camera frames are processed in memory and never stored or uploaded.

## How it measures

- **Placement:** phone on a stand 2–4 m away, whole body in frame. Side view is recommended (bend, knees and stoop); front view adds side bend. Angled views are rejected at calibration.
- **Forward bend (CH1):** angle of the hip→shoulder line against the calibrated upright pose. It's trunk inclination, so it includes hip flexion; a camera can't see the lumbar curve.
- **Stoop cue:** trunk past 40° with knees bent less than 25° (side view).
- **Twist (CH2):** shoulder line vs hip line in the plane across the trunk, using the pose model's depth estimate. Approximate; it's the noisiest channel.
- **Side bend (CH2):** front view only.
- **Speed (CH3):** smoothed rate of change of the bend angle.
- **Tracking loss:** no cues while the trunk isn't seen; lost time, dropped reps and a changed view are flagged.

## Status: what is and isn't verified

| Part | Verified here | Not verified |
|---|---|---|
| Pose pipeline | 30 tests on synthetic keypoints with noise, depth noise, roll, frame jitter and dropouts | The pose model itself; real human motion (Tier 2) |
| Backend | Integration tests against real Postgres: authorization (IDOR), idempotency, validation, rate limits, k ≥ 5, retention, delete-all | Load testing, production deployment, email delivery |
| App | Widget tests of the full demo flow; `flutter build web`; browser check of setup, calibration and live cues | Android/iOS builds with the real camera and ML Kit on devices; overlay alignment on real previews |
| Validation | Statistics checked against textbook values; synthetic study | No real study run. Tier 2 and Tier 3 need participants and a mocap lab. |

## Next steps

1. Run the app on 3 Android and 2 iOS phones: camera rotation, front-camera mirroring, frame rate, speech latency, battery and heat.
2. Run Tier 2 (n ≥ 20, optical mocap, side and front views, stratified by body type, clothing, skin tone and lighting) and analyse it with `validation/tier2_analysis.py`. Adjust thresholds only from that data.
3. Before a field pilot: production secrets and hosting for the backend, legal review of the camera consent text.
