# Tier 2 validation analysis (PRD §11)

`tier2_analysis.py` compares LiftRight against optical motion capture and video
rep annotation, and checks the PRD v2.0 acceptance criteria (phone camera vs mocap). It uses only the
Python standard library.

```bash
python3 validation/tier2_analysis.py --angles angles.csv --reps reps.csv --out results/ --align-max-lag 0.5
python3 validation/tier2_analysis.py --demo --out /tmp/t2demo   # synthetic study, labelled as such
python3 -m unittest discover -s validation/test
```

| Criterion | Method | Target |
|---|---|---|
| Trunk inclination (bend) | Repeated-measures Bland–Altman, all samples | 95 % LoA within ±5° |
| Side bend (front view) | Repeated-measures Bland–Altman, all samples | 95 % LoA within ±5° |
| Axial twist | Bland–Altman on per-rep peak | 95 % LoA within ±10° |
| Trunk speed | RMSE on per-rep peak | < 20 °/s |
| Rep detection | F1 vs video annotation (one-to-one, ≥ 50 % overlap) | ≥ 0.95 |
| All channels | ICC(2,1) on per-rep peaks (reported) | — |
| Study size | Participants | n ≥ 20, otherwise "UNDERPOWERED" and never a pass |

Method notes:

- Many samples per participant aren't independent, so naive Bland–Altman limits would be too narrow. The tool uses the Bland & Altman (2007) variance-components method.
- Taking the max of noisy samples biases per-rep peaks upward. Both streams are smoothed identically (50 ms by default, `--peak-smooth`) before peak extraction.
- `--align-max-lag` corrects a per-participant clock offset by cross-correlating flexion.
- ICC is checked against the Shrout & Fleiss (1979) worked example in the tests.

A channel missing from the input (side bend from side-view recordings) is skipped.

Input format: see the docstring at the top of `tier2_analysis.py`.

Outputs: `report.md`, `report.json` and a Bland–Altman SVG per channel.
