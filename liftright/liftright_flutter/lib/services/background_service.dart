import 'package:flutter/foundation.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Keeps a session alive with the screen locked (F-07): an Android
/// foreground service with an ongoing notification. On iOS, BLE background
/// mode (Info.plist `bluetooth-central`) keeps notifications flowing.
class BackgroundService {
  static bool get _android => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static void init() {
    if (!_android) return;
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'liftright_session',
        channelName: 'LiftRight session',
        channelDescription: 'Shown while a LiftRight session is recording',
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(showNotification: false),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.nothing(),
        allowWakeLock: true,
      ),
    );
  }

  static Future<void> start() async {
    if (kIsWeb) return;
    try {
      await _start();
    } catch (_) {
      // Plugin unavailable (tests/desktop): the session still runs in the foreground.
    }
  }

  static Future<void> _start() async {
    if (_android) {
      await FlutterForegroundTask.startService(
        serviceTypes: [ForegroundServiceTypes.connectedDevice],
        notificationTitle: 'LiftRight session running',
        notificationText: 'Movement cues stay on while the screen is locked',
      );
    } else {
      await WakelockPlus.enable();
    }
  }

  static Future<void> stop() async {
    if (kIsWeb) return;
    try {
      await _stop();
    } catch (_) {}
  }

  static Future<void> _stop() async {
    if (_android) {
      await FlutterForegroundTask.stopService();
    } else {
      await WakelockPlus.disable();
    }
  }
}
