import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'client.dart';
import 'screens/calibrate_screen.dart';
import 'screens/history_screen.dart';
import 'screens/live_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/pair_screen.dart';
import 'screens/settings_screen.dart';
import 'sensors/sensor_source.dart';
import 'services/background_service.dart';
import 'services/local_store.dart';
import 'services/sync_service.dart';
import 'state/app_state.dart';
import 'theme.dart';
import 'widgets/scope_widgets.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  BackgroundService.init();
  final store = await LocalStore.open();
  await store.purgeOld();
  final app = AppState(store)
    ..sync = SyncService(
      store: store,
      uploadSession: (s) => client.liftSession.upload(s),
      uploadCalibration: (c) => client.account.uploadCalibration(c),
      isSignedIn: () => client.auth.isAuthenticated,
    );
  client.auth.authInfoListenable.addListener(() {
    if (client.auth.isAuthenticated) unawaited(app.syncNow());
  });
  runApp(LiftRightApp(app: app));
}

class LiftRightApp extends StatelessWidget {
  final AppState app;
  final bool backendAvailable;
  const LiftRightApp({super.key, required this.app, this.backendAvailable = true});

  @override
  Widget build(BuildContext context) => AppScope(
        state: app,
        child: MaterialApp(
          title: 'LiftRight',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          home: _Root(backendAvailable: backendAvailable),
        ),
      );
}

class _Root extends StatefulWidget {
  final bool backendAvailable;
  const _Root({required this.backendAvailable});
  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    if (!app.store.onboardingDone) {
      return OnboardingScreen(onDone: () async {
        await app.store.setOnboardingDone();
        setState(() {});
      });
    }
    return Scaffold(
      appBar: AppBar(title: Text(['LiftRight', 'History', 'Settings'][_tab])),
      body: IndexedStack(index: _tab, children: [
        const _SessionTab(),
        const HistoryScreen(),
        SettingsScreen(backendAvailable: widget.backendAvailable),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.sensors), label: 'Session'),
          NavigationDestination(icon: Icon(Icons.show_chart), label: 'History'),
          NavigationDestination(icon: Icon(Icons.tune), label: 'Settings'),
        ],
      ),
    );
  }
}

/// Home: pair -> calibrate -> start, with status for each step.
class _SessionTab extends StatelessWidget {
  const _SessionTab();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return StreamBuilder<SourceState>(
      stream: app.source.state,
      initialData: app.source.currentState,
      builder: (context, snap) {
        final connected = snap.data == SourceState.connected || snap.data == SourceState.streaming;
        final cal = app.calibration;
        final calOk = cal != null;
        return ListView(padding: const EdgeInsets.all(16), children: [
          _StepTile(
            n: 1,
            title: 'Pair sensors',
            status: connected
                ? 'Connected · ${app.source.label}'
                : (snap.data == SourceState.error ? 'Connection lost, pair again' : app.source.label),
            done: connected,
            onTap: () => Navigator.push(context, MaterialPageRoute<bool>(builder: (_) => const PairScreen())),
          ),
          _StepTile(
            n: 2,
            title: 'Calibrate',
            status: calOk ? 'Saved ${_ago(cal.at)}' : 'Required before the first session',
            done: calOk,
            enabled: connected,
            onTap: () =>
                Navigator.push(context, MaterialPageRoute<bool>(builder: (_) => const CalibrateScreen())),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 72,
            child: FilledButton(
              key: const Key('home.start'),
              onPressed: connected && calOk
                  ? () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const LiveScreen()))
                  : null,
              child: const Text('START SESSION', style: TextStyle(fontSize: 20)),
            ),
          ),
          const SizedBox(height: 16),
          Text(
              'Mode: ${app.mode.name} · thresholds ${app.config.flexionThresholdDeg.round()}° / '
              '${app.config.twistThresholdDeg.round()}° / ${app.config.lateralThresholdDeg.round()}° / '
              '${app.config.speedThresholdDps.round()}°/s',
              style: labelStyle.copyWith(letterSpacing: 0)),
          const SizedBox(height: 16),
          const BoundaryNote(),
        ]);
      },
    );
  }

  static String _ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'just now';
    if (d.inHours < 1) return '${d.inMinutes} min ago';
    if (d.inDays < 1) return '${d.inHours} h ago';
    return '${d.inDays} d ago';
  }
}

class _StepTile extends StatelessWidget {
  final int n;
  final String title, status;
  final bool done, enabled;
  final VoidCallback onTap;
  const _StepTile(
      {required this.n, required this.title, required this.status, required this.done, required this.onTap, this.enabled = true});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Card(
          child: ListTile(
            enabled: enabled,
            onTap: onTap,
            leading: Text('0$n', style: monoStyle.copyWith(color: Scope.accent, fontWeight: FontWeight.w700, fontSize: 18)),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(status, style: labelStyle.copyWith(letterSpacing: 0)),
            trailing: Icon(done ? Icons.check_circle : Icons.chevron_right, color: done ? Scope.accent : Scope.muted),
          ),
        ),
      );
}
