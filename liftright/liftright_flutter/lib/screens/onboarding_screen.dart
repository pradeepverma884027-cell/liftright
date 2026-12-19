// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/scope_widgets.dart';

/// First run: what LiftRight is and isn't, and how data is handled (G1, G8, G10).
class OnboardingScreen extends StatefulWidget {
  final VoidCallback onDone;
  const OnboardingScreen({super.key, required this.onDone});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool _understood = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'CH00 · WELCOME',
              style: labelStyle.copyWith(color: Scope.accent),
            ),
            const SizedBox(height: 8),
            Text(
              'LiftRight',
              style: monoStyle.copyWith(
                fontSize: 40,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'A movement-exposure coach that uses only your phone. Stand it up a few metres '
              'away, and it speaks up when your lift crosses a threshold you control. No extra hardware.',
              style: TextStyle(color: Scope.muted, fontSize: 16),
            ),
            const SectionHeader('WHAT IT DOES', 'Measures, cues, summarises'),
            const _Bullet(
              'Watches forward bend, knee bend, side bend, twist and bending speed through the camera.',
            ),
            const _Bullet(
              'A pose model on this phone finds body points in each frame. Everything after that is fixed formulas.',
            ),
            const _Bullet(
              'Gives a spoken or tone cue when a threshold is crossed, and a summary after each session.',
            ),
            const SectionHeader('WHAT IT DOES NOT DO', 'Limits'),
            const _Bullet(
              'It does not diagnose or treat back pain or predict injury.',
            ),
            const _Bullet('It does not tell you how much weight to lift.'),
            const _Bullet(
              'No cue does not mean a lift was safe. It means it stayed within your thresholds.',
            ),
            const _Bullet(
              'A camera sees your trunk line, not your spine curve, and twist is approximate. '
              'Treat the numbers as coaching estimates.',
            ),
            const _Bullet(
              'Lift in a clear space. Don\'t look at the phone mid-lift; listen for the cue. '
              'If you had spine surgery in the last 6 weeks, use it only with clinician sign-off.',
            ),
            const SectionHeader('YOUR DATA', 'You own it'),
            const _Bullet(
              'Video is processed in memory and never saved or uploaded. Not even on this phone.',
            ),
            const _Bullet(
              'Works fully offline. Signing in is optional and only syncs session summaries.',
            ),
            const _Bullet(
              'Employers never see you individually. Team views need 5+ people who opted in.',
            ),
            const _Bullet(
              'Export or delete everything at any time in Settings.',
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              value: _understood,
              onChanged: (v) => setState(() => _understood = v ?? false),
              title: const Text(
                'I understand LiftRight is a coaching tool, not a medical or safety device.',
              ),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('onboarding.continue'),
              onPressed: _understood ? widget.onDone : null,
              child: const Text('CONTINUE'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;
  const _Bullet(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '▸ ',
          style: TextStyle(color: Scope.accent, fontFamily: Scope.mono),
        ),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
