import 'dart:convert';

import 'package:liftright_core/liftright_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// On-device persistence. Raw IMU data is never stored here or uploaded;
/// only calibration and session summaries (PRD §09/B-02).
class LocalStore {
  final SharedPreferences prefs;
  LocalStore(this.prefs);

  static Future<LocalStore> open() async => LocalStore(await SharedPreferences.getInstance());

  static const _kSettings = 'settings.v1',
      _kCal = 'calibration.v1',
      _kSessions = 'sessions.v1',
      _kQueue = 'syncQueue.v1',
      _kOnboard = 'onboarding.v1',
      _kRetention = 'retentionDays.v1';

  // ---- settings ----
  Map<String, dynamic> get settings =>
      jsonDecode(prefs.getString(_kSettings) ?? '{}') as Map<String, dynamic>;
  Future<void> saveSettings(Map<String, dynamic> s) => prefs.setString(_kSettings, jsonEncode(s));

  bool get onboardingDone => prefs.getBool(_kOnboard) ?? false;
  Future<void> setOnboardingDone() => prefs.setBool(_kOnboard, true);

  int get retentionDays => prefs.getInt(_kRetention) ?? 90;
  Future<void> setRetentionDays(int d) => prefs.setInt(_kRetention, d);

  // ---- calibration ----
  ({String id, PairCalibration cal, DateTime at})? get calibration {
    final s = prefs.getString(_kCal);
    if (s == null) return null;
    final j = jsonDecode(s) as Map<String, dynamic>;
    return (
      id: j['id'] as String,
      at: DateTime.parse(j['at'] as String),
      cal: PairCalibration(
        SensorCalibration.fromJson(j['thorax'] as Map<String, dynamic>),
        SensorCalibration.fromJson(j['pelvis'] as Map<String, dynamic>),
      ),
    );
  }

  Future<void> saveCalibration(String id, PairCalibration c, DateTime at) =>
      prefs.setString(
          _kCal,
          jsonEncode({
            'id': id,
            'at': at.toUtc().toIso8601String(),
            'thorax': c.thorax.toJson(),
            'pelvis': c.pelvis.toJson(),
          }));

  // ---- sessions (local history) ----
  List<SessionSummary> get sessions {
    final raw = prefs.getStringList(_kSessions) ?? const [];
    return [for (final s in raw) SessionSummary.fromJson(jsonDecode(s) as Map<String, dynamic>)]
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
  }

  Future<void> addSession(SessionSummary s) async {
    final raw = prefs.getStringList(_kSessions) ?? <String>[];
    raw.add(jsonEncode(s.toJson()));
    await prefs.setStringList(_kSessions, raw);
    await enqueue(s.id);
  }

  Future<void> deleteSession(String id) async {
    final raw = prefs.getStringList(_kSessions) ?? <String>[];
    raw.removeWhere((s) => (jsonDecode(s) as Map)['id'] == id);
    await prefs.setStringList(_kSessions, raw);
    await dequeue(id);
  }

  /// Local retention mirrors the server rule (B-06). Returns deleted count.
  Future<int> purgeOld({DateTime? now}) async {
    final cutoff = (now ?? DateTime.now()).subtract(Duration(days: retentionDays));
    final all = sessions;
    final old = all.where((s) => s.startedAt.isBefore(cutoff)).toList();
    for (final s in old) {
      await deleteSession(s.id);
    }
    return old.length;
  }

  // ---- sync queue (idempotent upload, G16) ----
  List<String> get queue => prefs.getStringList(_kQueue) ?? const [];
  Future<void> enqueue(String id) async {
    final q = [...queue];
    if (!q.contains(id)) q.add(id);
    await prefs.setStringList(_kQueue, q);
  }

  Future<void> dequeue(String id) async =>
      prefs.setStringList(_kQueue, [...queue]..remove(id));

  /// "Delete all" on the device (S-04).
  Future<void> wipe() async {
    for (final k in [_kSettings, _kCal, _kSessions, _kQueue, _kOnboard, _kRetention]) {
      await prefs.remove(k);
    }
  }

  String exportJson() => const JsonEncoder.withIndent('  ').convert({
        'exportedAt': DateTime.now().toUtc().toIso8601String(),
        'settings': settings,
        'retentionDays': retentionDays,
        'sessions': [for (final s in sessions) s.toJson()],
      });
}
