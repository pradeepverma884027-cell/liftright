#!/usr/bin/env python3
"""LiftRight Tier 2 validation: LiftRight (phone camera) vs optical motion capture.

Standard library only (no numpy/scipy) so it runs on any lab machine.

Inputs (CSV, header row required)
---------------------------------
angles.csv   participant,t,channel,liftright,reference
             channel in {flexion, lateral, twist, speed}; t in seconds.
             Both systems resampled onto the same time base (e.g. 30 Hz).
             lateral comes from front-view recordings only; a missing
             channel is skipped, not failed.
reps.csv     participant,source,start,end
             source in {reference, liftright}. Reference = video annotation.

What it computes (acceptance criteria from PRD v2.0 §11)
--------------------------------------------------------
flexion, lateral : repeated-measures Bland-Altman on all samples
                   (Bland & Altman 2007, method for multiple observations per
                   subject; naive LoA would be too narrow). Pass if both 95%
                   limits of agreement lie within +-5 deg.
twist            : Bland-Altman on per-rep PEAK |twist|. Pass if LoA within +-10.
speed            : RMSE of per-rep peak |sagittal speed|. Pass if < 20 deg/s.
rep detection    : F1 of LiftRight reps vs reference (one-to-one matching,
                   temporal overlap >= 50% of the reference rep). Pass >= 0.95.
All channels     : ICC(2,1) (two-way random, absolute agreement, single
                   measure; Shrout & Fleiss 1979) on per-rep peaks, RMSE.
Study size       : the PRD requires n >= 20 participants; fewer is reported as
                   "underpowered", never as a pass.

Optional per-participant clock alignment (--align-max-lag S) shifts the
LiftRight stream by the lag that maximises correlation on the flexion channel.

Outputs: report.md, report.json and one Bland-Altman SVG per channel.
"""
from __future__ import annotations

import argparse
import csv
import json
import math
import os
import random
import sys
from collections import defaultdict

CRITERIA = {
    "flexion": ("loa", 5.0),
    "lateral": ("loa", 5.0),
    "twist": ("loa", 10.0),
    "speed": ("rmse", 20.0),
}
MIN_PARTICIPANTS = 20
F1_TARGET = 0.95


# ----------------------------------------------------------------- stats ---
def mean(xs):
    xs = list(xs)
    return sum(xs) / len(xs)


def variance(xs, ddof=1):
    m = mean(xs)
    return sum((x - m) ** 2 for x in xs) / (len(xs) - ddof)


def bland_altman(pairs_by_subject):
    """Repeated-measures Bland-Altman (Bland & Altman 2007, J Biopharm Stat,
    'true value varies' case). pairs_by_subject: {subject: [(device, ref), ...]}.
    Returns bias, sd_total, loa_low, loa_high, n_subjects, n_obs."""
    diffs = {s: [d - r for d, r in p] for s, p in pairs_by_subject.items() if p}
    subjects = list(diffs)
    n = sum(len(v) for v in diffs.values())
    k = len(subjects)
    bias = sum(sum(v) for v in diffs.values()) / n
    if k == 1:
        sd = math.sqrt(variance(diffs[subjects[0]])) if n > 1 else 0.0
    else:
        # One-way random-effects ANOVA on the differences.
        means = {s: sum(v) / len(v) for s, v in diffs.items()}
        ss_within = sum(sum((x - means[s]) ** 2 for x in v) for s, v in diffs.items())
        ss_between = sum(len(v) * (means[s] - bias) ** 2 for s, v in diffs.items())
        ms_w = ss_within / (n - k) if n > k else 0.0
        ms_b = ss_between / (k - 1)
        divisor = (n ** 2 - sum(len(v) ** 2 for v in diffs.values())) / ((k - 1) * n)
        var_b = max(0.0, (ms_b - ms_w) / divisor)
        sd = math.sqrt(var_b + ms_w)
    return {
        "bias": bias,
        "sd": sd,
        "loa_low": bias - 1.96 * sd,
        "loa_high": bias + 1.96 * sd,
        "n_subjects": k,
        "n_obs": n,
    }


def rmse(pairs):
    return math.sqrt(sum((d - r) ** 2 for d, r in pairs) / len(pairs)) if pairs else float("nan")


def icc_2_1(rows):
    """ICC(2,1): rows = list of [rater1, rater2, ...] per target."""
    n, k = len(rows), len(rows[0])
    if n < 2:
        return float("nan")
    grand = mean(x for r in rows for x in r)
    row_means = [mean(r) for r in rows]
    col_means = [mean(r[j] for r in rows) for j in range(k)]
    ss_rows = k * sum((m - grand) ** 2 for m in row_means)
    ss_cols = n * sum((m - grand) ** 2 for m in col_means)
    ss_total = sum((x - grand) ** 2 for r in rows for x in r)
    ss_err = ss_total - ss_rows - ss_cols
    msr = ss_rows / (n - 1)
    msc = ss_cols / (k - 1)
    mse = ss_err / ((n - 1) * (k - 1))
    denom = msr + (k - 1) * mse + k * (msc - mse) / n
    return (msr - mse) / denom if denom else float("nan")


def icc_3_1(rows):
    n, k = len(rows), len(rows[0])
    grand = mean(x for r in rows for x in r)
    ss_rows = k * sum((mean(r) - grand) ** 2 for r in rows)
    ss_cols = n * sum((mean(r[j] for r in rows) - grand) ** 2 for j in range(k))
    ss_err = sum((x - grand) ** 2 for r in rows for x in r) - ss_rows - ss_cols
    msr, mse = ss_rows / (n - 1), ss_err / ((n - 1) * (k - 1))
    return (msr - mse) / (msr + (k - 1) * mse)


def match_reps(reference, detected, min_overlap=0.5):
    """One-to-one greedy match by overlap fraction of the reference rep."""
    cands = []
    for i, (rs, re_) in enumerate(reference):
        for j, (ds, de) in enumerate(detected):
            ov = min(re_, de) - max(rs, ds)
            if ov > 0:
                frac = ov / max(re_ - rs, 1e-9)
                if frac >= min_overlap:
                    cands.append((frac, i, j))
    cands.sort(reverse=True)
    used_r, used_d, pairs = set(), set(), []
    for _, i, j in cands:
        if i not in used_r and j not in used_d:
            used_r.add(i)
            used_d.add(j)
            pairs.append((i, j))
    tp = len(pairs)
    return {"tp": tp, "fp": len(detected) - tp, "fn": len(reference) - tp, "pairs": pairs}


def f1(tp, fp, fn):
    p = tp / (tp + fp) if tp + fp else 0.0
    r = tp / (tp + fn) if tp + fn else 0.0
    return (2 * p * r / (p + r) if p + r else 0.0), p, r


def best_lag(dev, ref, max_shift):
    """Integer sample shift of dev that maximises Pearson correlation."""
    best, best_r = 0, -2.0
    for s in range(-max_shift, max_shift + 1):
        a = dev[max(0, s): len(dev) + min(0, s)]
        b = ref[max(0, -s): len(ref) + min(0, -s)]
        m = min(len(a), len(b))
        if m < 10:
            continue
        a, b = a[:m], b[:m]
        ma, mb = mean(a), mean(b)
        sa = math.sqrt(sum((x - ma) ** 2 for x in a))
        sb = math.sqrt(sum((x - mb) ** 2 for x in b))
        if sa == 0 or sb == 0:
            continue
        r = sum((x - ma) * (y - mb) for x, y in zip(a, b)) / (sa * sb)
        if r > best_r:
            best, best_r = s, r
    return best


# ------------------------------------------------------------------- I/O ---
def read_angles(path):
    data = defaultdict(lambda: defaultdict(list))  # p -> ch -> [(t, dev, ref)]
    with open(path, newline="") as f:
        for row in csv.DictReader(f):
            ch = row["channel"].strip().lower()
            if ch not in CRITERIA:
                raise SystemExit(f"unknown channel {ch!r} in {path}")
            data[row["participant"]][ch].append(
                (float(row["t"]), float(row["liftright"]), float(row["reference"])))
    for p in data.values():
        for v in p.values():
            v.sort()
    return data


def read_reps(path):
    reps = defaultdict(lambda: {"reference": [], "liftright": []})
    with open(path, newline="") as f:
        for row in csv.DictReader(f):
            src = row["source"].strip().lower()
            if src not in ("reference", "liftright"):
                raise SystemExit(f"unknown source {src!r} in {path}")
            reps[row["participant"]][src].append((float(row["start"]), float(row["end"])))
    for r in reps.values():
        r["reference"].sort()
        r["liftright"].sort()
    return reps


def ba_svg(points, ba, title, limit, path):
    """Minimal Bland-Altman plot: x = mean of methods, y = difference."""
    W, H, P = 640, 400, 50
    xs = [(d + r) / 2 for d, r in points]
    ys = [d - r for d, r in points]
    x0, x1 = min(xs), max(xs)
    ymax = max([abs(y) for y in ys] + [abs(ba["loa_low"]), abs(ba["loa_high"]), limit]) * 1.15
    sx = lambda x: P + (x - x0) / ((x1 - x0) or 1) * (W - 2 * P)
    sy = lambda y: H / 2 - y / ymax * (H / 2 - P)
    step = max(1, len(points) // 4000)  # keep the file small
    dots = "".join(f'<circle cx="{sx(x):.1f}" cy="{sy(y):.1f}" r="1.6"/>'
                   for x, y in list(zip(xs, ys))[::step])

    def hline(y, cls, label):
        return (f'<line class="{cls}" x1="{P}" x2="{W - P}" y1="{sy(y):.1f}" y2="{sy(y):.1f}"/>'
                f'<text x="{W - P + 4}" y="{sy(y) + 4:.1f}">{label}</text>')

    svg = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W + 60} {H}" font-family="sans-serif" font-size="11">
<style>circle{{fill:#1f6feb;fill-opacity:.35}} .bias{{stroke:#111;stroke-width:1.5}} .loa{{stroke:#d1242f;stroke-dasharray:5 4}} .lim{{stroke:#1a7f37;stroke-dasharray:2 3}} .ax{{stroke:#888}}</style>
<text x="{P}" y="20" font-size="14" font-weight="bold">{title}</text>
<line class="ax" x1="{P}" x2="{P}" y1="{P}" y2="{H - P}"/><line class="ax" x1="{P}" x2="{W - P}" y1="{sy(0):.1f}" y2="{sy(0):.1f}"/>
{dots}
{hline(ba["bias"], "bias", f'bias {ba["bias"]:+.2f}')}
{hline(ba["loa_high"], "loa", f'+LoA {ba["loa_high"]:+.2f}')}
{hline(ba["loa_low"], "loa", f'-LoA {ba["loa_low"]:+.2f}')}
{hline(limit, "lim", f'+{limit:g}')}
{hline(-limit, "lim", f'-{limit:g}')}
<text x="{W / 2}" y="{H - 12}" text-anchor="middle">mean of LiftRight and reference (deg or deg/s)</text>
<text x="14" y="{H / 2}" transform="rotate(-90 14 {H / 2})" text-anchor="middle">LiftRight - reference</text>
</svg>'''
    with open(path, "w") as f:
        f.write(svg)


# -------------------------------------------------------------- analysis ---
def smooth(samples, window):
    """Centred moving average of the device (1) and reference (2) columns.
    Taking max() of raw noisy samples biases per-rep peaks upward (the
    maximum of noise is not zero), so both streams are smoothed identically
    before peak extraction."""
    if window <= 1:
        return samples
    h = window // 2
    n = len(samples)
    cd = [0.0]; cr = [0.0]
    for s in samples:
        cd.append(cd[-1] + s[1]); cr.append(cr[-1] + s[2])
    out = []
    for i, s in enumerate(samples):
        a, b = max(0, i - h), min(n, i + h + 1)
        out.append((s[0], (cd[b] - cd[a]) / (b - a), (cr[b] - cr[a]) / (b - a)))
    return out


def peak_in(samples, start, end, idx):
    vals = [abs(s[idx]) for s in samples if start <= s[0] <= end]
    return max(vals) if vals else None


def analyse(angles, reps, align_max_lag=0.0, outdir=".", peak_smooth=0.05):
    os.makedirs(outdir, exist_ok=True)
    participants = sorted(set(angles) | set(reps))
    lags = {}
    if align_max_lag > 0:
        for p in participants:
            fl = angles.get(p, {}).get("flexion", [])
            if len(fl) > 20:
                dt = (fl[-1][0] - fl[0][0]) / (len(fl) - 1)
                shift = best_lag([s[1] for s in fl], [s[2] for s in fl], int(align_max_lag / dt))
                lags[p] = shift
                if shift:
                    for ch, ss in angles[p].items():
                        dev = [s[1] for s in ss]
                        n = len(ss)
                        angles[p][ch] = [
                            (ss[i][0], dev[i + shift], ss[i][2])
                            for i in range(n) if 0 <= i + shift < n]

    results = {"participants": len(participants), "lag_samples": lags, "channels": {}}

    # Per-rep peaks (reference-annotated reps) for twist/speed and ICC.
    peaks = defaultdict(lambda: defaultdict(list))  # ch -> p -> [(dev, ref)]
    smoothed = {}
    for p in participants:
        smoothed[p] = {}
        for ch, ss in angles.get(p, {}).items():
            dt = (ss[-1][0] - ss[0][0]) / (len(ss) - 1) if len(ss) > 1 else 0.01
            smoothed[p][ch] = smooth(ss, int(round(peak_smooth / dt)) | 1 if peak_smooth > 0 else 1)
    results["peak_smooth_s"] = peak_smooth
    for p in participants:
        for (s, e) in reps.get(p, {}).get("reference", []):
            for ch, ss in smoothed.get(p, {}).items():
                d, r = peak_in(ss, s, e, 1), peak_in(ss, s, e, 2)
                if d is not None and r is not None:
                    peaks[ch][p].append((d, r))

    for ch, (kind, limit) in CRITERIA.items():
        per_subject = {p: [(s[1], s[2]) for s in angles.get(p, {}).get(ch, [])] for p in participants}
        per_subject = {p: v for p, v in per_subject.items() if v}
        if ch in ("twist", "speed"):
            per_subject = {p: v for p, v in peaks[ch].items() if v}
        if not per_subject:
            continue
        flat = [x for v in per_subject.values() for x in v]
        ba = bland_altman(per_subject)
        peak_rows = [[d, r] for v in peaks[ch].values() for d, r in v]
        res = {
            "basis": "per-rep peak" if ch in ("twist", "speed") else "all samples",
            **ba,
            "rmse": rmse(flat),
            "icc_2_1_peaks": icc_2_1(peak_rows) if len(peak_rows) >= 2 else None,
            "criterion": f"LoA within +-{limit:g}" if kind == "loa" else f"RMSE < {limit:g}",
        }
        res["pass"] = (max(abs(ba["loa_low"]), abs(ba["loa_high"])) <= limit) if kind == "loa" else (res["rmse"] < limit)
        results["channels"][ch] = res
        ba_svg(flat, ba, f"{ch}: LiftRight vs reference ({res['basis']})", limit,
               os.path.join(outdir, f"bland_altman_{ch}.svg"))

    tp = fp = fn = 0
    for p in participants:
        m = match_reps(reps.get(p, {}).get("reference", []), reps.get(p, {}).get("liftright", []))
        tp, fp, fn = tp + m["tp"], fp + m["fp"], fn + m["fn"]
    if tp + fp + fn:
        score, prec, rec = f1(tp, fp, fn)
        results["reps"] = {"tp": tp, "fp": fp, "fn": fn, "precision": prec, "recall": rec,
                           "f1": score, "criterion": f"F1 >= {F1_TARGET}", "pass": score >= F1_TARGET}

    powered = len(participants) >= MIN_PARTICIPANTS
    checks = [c["pass"] for c in results["channels"].values()] + ([results["reps"]["pass"]] if "reps" in results else [])
    results["powered"] = powered
    results["verdict"] = ("UNDERPOWERED (n < %d): descriptive only" % MIN_PARTICIPANTS) if not powered \
        else ("MEETS PRD TIER 2 CRITERIA" if checks and all(checks) else "DOES NOT MEET PRD TIER 2 CRITERIA")
    return results


def write_report(results, outdir):
    with open(os.path.join(outdir, "report.json"), "w") as f:
        json.dump(results, f, indent=2)
    L = ["# LiftRight Tier 2 validation report", "",
         f"Participants: **{results['participants']}** (PRD requires >= {MIN_PARTICIPANTS})", "",
         f"**Verdict: {results['verdict']}**", "",
         "| Channel | Basis | n obs | Bias | 95% LoA | RMSE | ICC(2,1) peaks | Criterion | Result |",
         "|---|---|---:|---:|---|---:|---:|---|---|"]
    for ch, r in results["channels"].items():
        icc = "—" if r["icc_2_1_peaks"] is None else f"{r['icc_2_1_peaks']:.3f}"
        L.append(f"| {ch} | {r['basis']} | {r['n_obs']} | {r['bias']:+.2f} | "
                 f"[{r['loa_low']:+.2f}, {r['loa_high']:+.2f}] | {r['rmse']:.2f} | {icc} | "
                 f"{r['criterion']} | {'pass' if r['pass'] else '**fail**'} |")
    if "reps" in results:
        r = results["reps"]
        L += ["", f"Rep detection: TP {r['tp']}, FP {r['fp']}, FN {r['fn']} — precision {r['precision']:.3f}, "
                  f"recall {r['recall']:.3f}, **F1 {r['f1']:.3f}** ({r['criterion']}: {'pass' if r['pass'] else 'fail'})"]
    if results["lag_samples"]:
        L += ["", "Clock alignment (LiftRight shift, samples): " +
              ", ".join(f"{p}: {s:+d}" for p, s in sorted(results["lag_samples"].items()))]
    L += ["", "Units: degrees (flexion, lateral, twist), deg/s (speed). Bland-Altman for all-sample "
              "channels uses the repeated-measures method of Bland & Altman (2007).",
          f"Per-rep peaks use a {results['peak_smooth_s']:g} s moving average on both streams "
          "(removes the upward bias of max-of-noise).",
          "", "Plots: " + ", ".join(f"`bland_altman_{c}.svg`" for c in results["channels"])]
    with open(os.path.join(outdir, "report.md"), "w") as f:
        f.write("\n".join(L) + "\n")


# ------------------------------------------------------------------ demo ---
def make_demo(outdir, n=20, seed=7):
    """Synthetic study so the pipeline can be exercised end to end. NOT data."""
    rng = random.Random(seed)
    os.makedirs(outdir, exist_ok=True)
    ap, rp = os.path.join(outdir, "angles.csv"), os.path.join(outdir, "reps.csv")
    with open(ap, "w", newline="") as fa, open(rp, "w", newline="") as fr:
        wa, wr = csv.writer(fa), csv.writer(fr)
        wa.writerow(["participant", "t", "channel", "liftright", "reference"])
        wr.writerow(["participant", "source", "start", "end"])
        for i in range(n):
            p = f"P{i + 1:02d}"
            offs = {c: rng.gauss(0, 0.6) for c in CRITERIA}
            t, reps = 0.0, []
            while t < 40:
                dur, depth = rng.uniform(1.6, 2.6), rng.uniform(25, 70)
                reps.append((t + 1.0, t + 1.0 + dur, depth, rng.uniform(-15, 15), rng.uniform(-6, 6)))
                t += dur + rng.uniform(1.5, 3.0)
            drift = {c: 0.0 for c in CRITERIA}
            for k in range(int(t * 100)):
                tt = k / 100
                for c in drift:  # slow, correlated error (e.g. keypoint bias from clothing)
                    drift[c] = 0.995 * drift[c] + rng.gauss(0, 0.1)
                fl = lat = tw = sp = 0.0
                for (s, e, d, w, l) in reps:
                    if s <= tt <= e:
                        ph = (tt - s) / (e - s)
                        fl = d * math.sin(math.pi * ph) ** 2
                        sp = d * math.pi / (e - s) * math.sin(2 * math.pi * ph)
                        tw, lat = w * math.sin(math.pi * ph), l * math.sin(math.pi * ph)
                for ch, ref, scale, white in (("flexion", fl, 1.0, 0.2), ("lateral", lat, 0.8, 0.2),
                                              ("twist", tw, 1.6, 0.3), ("speed", sp, 3.0, 1.0)):
                    dev = ref + offs[ch] + scale * drift[ch] + rng.gauss(0, white)
                    wa.writerow([p, f"{tt:.2f}", ch, f"{dev:.3f}", f"{ref:.3f}"])
            for (s, e, *_ ) in reps:
                wr.writerow([p, "reference", f"{s:.2f}", f"{e:.2f}"])
                if rng.random() > 0.01:
                    j = rng.gauss(0, 0.08)
                    wr.writerow([p, "liftright", f"{s + j + 0.1:.2f}", f"{e + j - 0.1:.2f}"])
    return ap, rp


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--angles", help="angles.csv")
    ap.add_argument("--reps", help="reps.csv")
    ap.add_argument("--out", default="tier2_out", help="output directory")
    ap.add_argument("--align-max-lag", type=float, default=0.0, metavar="S",
                    help="search +-S seconds for per-participant clock offset (flexion xcorr)")
    ap.add_argument("--peak-smooth", type=float, default=0.05, metavar="S",
                    help="moving-average window applied to both streams before per-rep peaks (default 0.05 s)")
    ap.add_argument("--demo", action="store_true", help="generate a SYNTHETIC study and analyse it")
    a = ap.parse_args(argv)
    if a.demo:
        a.angles, a.reps = make_demo(a.out)
    if not (a.angles and a.reps):
        ap.error("--angles and --reps are required (or use --demo)")
    res = analyse(read_angles(a.angles), read_reps(a.reps), a.align_max_lag, a.out, a.peak_smooth)
    write_report(res, a.out)
    if a.demo:
        res["verdict"] += " [SYNTHETIC DEMO DATA]"
    print(res["verdict"])
    print(f"report: {os.path.join(a.out, 'report.md')}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
