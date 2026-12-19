import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:liftright_core/liftright_core.dart';

/// How cues reach the lifter. The phone stands 2-4 m away, so cues are
/// spoken or played as tones, and the screen flashes for anyone watching.
enum CueMode { voice, tone }

/// Per-channel cue (PRD §08 feedback matrix). Phrases describe the movement,
/// never a verdict: no "safe", "good lift" or "correct form" (G10).
class CueService {
  CueMode mode = CueMode.voice;
  FlutterTts? _tts;
  bool _ttsReady = false;
  int cuesSent = 0;

  static const phrases = <Channel, String>{
    Channel.flexion: 'Less forward bend',
    Channel.twist: 'Turn your feet, not your back',
    Channel.lateral: 'Stay level',
    Channel.speed: 'Slower',
    Channel.stoop: 'Bend your knees',
  };

  /// Tone repeats per channel, so cues are distinguishable without words.
  static const toneRepeats = <Channel, int>{
    Channel.flexion: 1,
    Channel.stoop: 1,
    Channel.twist: 2,
    Channel.lateral: 2,
    Channel.speed: 3,
  };

  /// Never throws: a missing speech engine must not stop a session.
  Future<void> cue(Channel c) async {
    cuesSent++;
    try {
      if (mode == CueMode.voice && await _initTts()) {
        await _tts!.stop();
        await _tts!.speak(phrases[c]!);
      } else {
        for (var i = 0; i < (toneRepeats[c] ?? 1); i++) {
          await SystemSound.play(SystemSoundType.alert);
          await Future<void>.delayed(const Duration(milliseconds: 140));
        }
      }
    } catch (_) {
      // Platform without speech/audio (tests, some desktops).
    }
  }

  /// Short spoken instruction during setup (e.g. "Stand still").
  Future<void> say(String text) async {
    try {
      if (mode == CueMode.voice && await _initTts()) await _tts!.speak(text);
    } catch (_) {}
  }

  Future<bool> _initTts() async {
    if (_ttsReady) return true;
    try {
      _tts ??= FlutterTts();
      await _tts!.setSpeechRate(0.55);
      await _tts!.setVolume(1.0);
      _ttsReady = true;
    } catch (_) {
      _ttsReady = false;
    }
    return _ttsReady;
  }
}
