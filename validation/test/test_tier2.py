import math
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
import tier2_analysis as t2  # noqa: E402

# Shrout & Fleiss (1979) Table 2: 6 targets x 4 judges.
SF = [[9, 2, 5, 8], [6, 1, 3, 2], [8, 4, 6, 8], [7, 1, 2, 6], [10, 5, 6, 9], [6, 2, 4, 7]]


class Stats(unittest.TestCase):
    def test_icc_matches_shrout_fleiss(self):
        self.assertAlmostEqual(t2.icc_2_1(SF), 0.29, places=2)
        self.assertAlmostEqual(t2.icc_3_1(SF), 0.71, places=2)

    def test_icc_perfect_agreement(self):
        self.assertAlmostEqual(t2.icc_2_1([[1, 1], [5, 5], [3, 3]]), 1.0)

    def test_ba_single_subject_is_classic(self):
        pairs = [(10, 9), (12, 12), (8, 9), (15, 13), (11, 11)]
        ba = t2.bland_altman({"a": pairs})
        diffs = [1, 0, -1, 2, 0]
        sd = math.sqrt(sum((d - 0.4) ** 2 for d in diffs) / 4)
        self.assertAlmostEqual(ba["bias"], 0.4)
        self.assertAlmostEqual(ba["loa_high"], 0.4 + 1.96 * sd)

    def test_ba_repeated_measures_wider_than_naive(self):
        # Subjects with different constant offsets: naive SD of pooled diffs
        # understates nothing here, but between-subject variance must appear.
        data = {"a": [(x + 2, x) for x in range(50)], "b": [(x - 2, x) for x in range(50)]}
        ba = t2.bland_altman(data)
        self.assertAlmostEqual(ba["bias"], 0.0)
        self.assertGreater(ba["sd"], 2.0)  # ~2.83 with only 2 subjects

    def test_rep_matching_and_f1(self):
        ref = [(0, 2), (5, 7), (10, 12)]
        det = [(0.1, 1.9), (5.5, 7.2), (20, 21)]
        m = t2.match_reps(ref, det)
        self.assertEqual((m["tp"], m["fp"], m["fn"]), (2, 1, 1))
        f, p, r = t2.f1(m["tp"], m["fp"], m["fn"])
        self.assertAlmostEqual(f, 2 / 3)

    def test_rep_matching_is_one_to_one(self):
        m = t2.match_reps([(0, 2)], [(0, 2), (0.1, 1.9)])
        self.assertEqual((m["tp"], m["fp"]), (1, 1))

    def test_best_lag_recovers_shift(self):
        ref = [math.sin(i / 7) + (i % 13) / 13 for i in range(400)]
        dev = [0.0] * 5 + ref[:-5]  # dev lags by 5 samples
        self.assertEqual(t2.best_lag(dev, ref, 20), 5)


class PeakBias(unittest.TestCase):
    def test_smoothing_removes_max_of_noise_bias(self):
        import random
        rng = random.Random(1)
        ref = [(i / 100, 0.0, 10 * math.sin(math.pi * i / 200)) for i in range(201)]
        noisy = [(t, r + rng.gauss(0, 1.5), r) for t, _, r in ref]
        raw_bias = t2.peak_in(noisy, 0, 2, 1) - t2.peak_in(noisy, 0, 2, 2)
        sm = t2.smooth(noisy, 9)
        sm_bias = t2.peak_in(sm, 0, 2, 1) - t2.peak_in(sm, 0, 2, 2)
        self.assertGreater(raw_bias, 1.5)
        self.assertLess(abs(sm_bias), 1.2)


class EndToEnd(unittest.TestCase):
    def test_demo_study_runs_and_is_labelled(self):
        with tempfile.TemporaryDirectory() as d:
            ap, rp = t2.make_demo(d, n=20)
            res = t2.analyse(t2.read_angles(ap), t2.read_reps(rp), 0.0, d)
            t2.write_report(res, d)
            self.assertTrue(res["powered"])
            self.assertEqual(set(res["channels"]), {"flexion", "lateral", "twist", "speed"})
            self.assertGreater(res["reps"]["f1"], 0.9)
            for ch in res["channels"]:
                self.assertTrue(os.path.exists(os.path.join(d, f"bland_altman_{ch}.svg")))
            self.assertIn("Verdict", open(os.path.join(d, "report.md")).read())

    def test_small_study_never_passes(self):
        with tempfile.TemporaryDirectory() as d:
            ap, rp = t2.make_demo(d, n=3)
            res = t2.analyse(t2.read_angles(ap), t2.read_reps(rp), 0.0, d)
            self.assertFalse(res["powered"])
            self.assertTrue(res["verdict"].startswith("UNDERPOWERED"))

    def test_alignment_fixes_clock_offset(self):
        with tempfile.TemporaryDirectory() as d:
            ap, rp = t2.make_demo(d, n=1)
            angles = t2.read_angles(ap)
            for ch, ss in angles["P01"].items():  # delay LiftRight by 12 samples
                angles["P01"][ch] = [(ss[i][0], ss[i - 12][1] if i >= 12 else ss[0][1], ss[i][2])
                                     for i in range(len(ss))]
            res = t2.analyse(angles, t2.read_reps(rp), 0.3, d)
            self.assertEqual(res["lag_samples"]["P01"], 12)


if __name__ == "__main__":
    unittest.main()
