import 'package:flutter/services.dart';
import 'package:liftright_core/liftright_core.dart';
import 'package:vibration/vibration.dart';

enum FeedbackMode { haptic, audio, both }

/// Per-channel cue patterns (PRD §08 feedback matrix). Patterns differ by
/// count and length, so they are distinguishable through gloves and without
/// color (G15).
class FeedbackService {
  FeedbackMode mode = FeedbackMode.haptic;
  int intensity = 200; // 1-255 where amplitude control exists
  bool? _hasVibrator;

  /// Off/on durations in ms.
  static const patterns = <Channel, List<int>>{
    Channel.flexion: [0, 400],
    Channel.twist: [0, 120, 120, 120],
    Channel.lateral: [0, 120, 120, 120],
    Channel.speed: [0, 80, 80, 80, 80, 80],
  };

  /// Audio repeats per channel (low tone / double / triple tick approximated
  /// with system sounds, which are always available offline).
  static const audioRepeats = <Channel, int>{
    Channel.flexion: 1,
    Channel.twist: 2,
    Channel.lateral: 2,
    Channel.speed: 3,
  };

  int cuesSent = 0;

  /// Never throws: a missing vibrator or audio plugin must not stop a session.
  Future<void> cue(Channel c) async {
    cuesSent++;
    try {
      if (mode != FeedbackMode.audio) await _vibrate(c);
      if (mode != FeedbackMode.haptic) await _beep(c);
    } catch (_) {
      // Platform without vibration/audio support (tests, desktop, web).
    }
  }

  Future<void> _vibrate(Channel c) async {
    final p = patterns[c];
    if (p == null) return;
    _hasVibrator ??= await Vibration.hasVibrator();
    if (_hasVibrator!) {
      await Vibration.vibrate(
          pattern: p, intensities: [for (var i = 0; i < p.length; i++) i.isOdd ? intensity : 0]);
    } else {
      await HapticFeedback.heavyImpact();
    }
  }

  Future<void> _beep(Channel c) async {
    for (var i = 0; i < (audioRepeats[c] ?? 1); i++) {
      await SystemSound.play(SystemSoundType.alert);
      await Future<void>.delayed(const Duration(milliseconds: 140));
    }
  }
}
