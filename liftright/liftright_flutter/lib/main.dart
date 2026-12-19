import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liftright_core/liftright_core.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'client.dart';
import 'screens/history_screen.dart';
import 'screens/live_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/setup_screen.dart';
import 'services/local_store.dart';
import 'services/sync_service.dart';
import 'state/app_state.dart';
import 'theme.dart';
import 'widgets/scope_widgets.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await initializeClient();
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
  } catch (e, st) {
    // Show why the app couldn't start instead of closing on a blank screen.
    runApp(StartupErrorApp(error: e, stack: st));
  }
}

class StartupErrorApp extends StatelessWidget {
  final Object error;
  final StackTrace stack;
  const StartupErrorApp({super.key, required this.error, required this.stack});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    home: Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: SelectableText(
            'LiftRight could not start.\n\n'
            'Please send a screenshot of this screen.\n\n'
            '$error\n\n$stack',
          ),
        ),
      ),
    ),
  );
}

class LiftRightApp extends StatelessWidget {
  final AppState app;
  final bool backendAvailable;
  const LiftRightApp({
    super.key,
    required this.app,
    this.backendAvailable = true,
  });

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
      return OnboardingScreen(
        onDone: () async {
          await app.store.setOnboardingDone();
          setState(() {});
        },
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(['LiftRight', 'History', 'Settings'][_tab])),
      body: IndexedStack(
        index: _tab,
        children: [
          const _SessionTab(),
          const HistoryScreen(),
          SettingsScreen(backendAvailable: widget.backendAvailable),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.videocam_outlined),
            label: 'Session',
          ),
          NavigationDestination(icon: Icon(Icons.show_chart), label: 'History'),
          NavigationDestination(icon: Icon(Icons.tune), label: 'Settings'),
        ],
      ),
    );
  }
}

/// Home: camera setup + calibration -> start.
class _SessionTab extends StatelessWidget {
  const _SessionTab();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cal = app.calibration;
    final calOk = cal != null;
    final view = cal == null
        ? ''
        : ' · ${cal.view == CameraView.side ? 'side' : 'front'} view';
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _StepTile(
          n: 1,
          title: 'Set up camera',
          status: calOk
              ? 'Calibrated ${_ago(cal.createdAt ?? DateTime.now())}$view · ${app.source.label}'
              : 'Place the phone and calibrate · ${app.source.label}',
          done: calOk,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<bool>(builder: (_) => const SetupScreen()),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 72,
          child: FilledButton(
            key: const Key('home.start'),
            onPressed: calOk
                ? () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => const LiveScreen()),
                  )
                : null,
            child: const Text('START SESSION', style: TextStyle(fontSize: 20)),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Mode: ${app.mode.name} · cues: ${app.cues.mode.name} · thresholds bend ${app.config.flexionThresholdDeg.round()}° / '
          'twist ${app.config.twistThresholdDeg.round()}° / side ${app.config.lateralThresholdDeg.round()}° / '
          'speed ${app.config.speedThresholdDps.round()}°/s',
          style: labelStyle.copyWith(letterSpacing: 0),
        ),
        const SizedBox(height: 16),
        const BoundaryNote(),
      ],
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
  final bool done;
  final VoidCallback onTap;
  const _StepTile({
    required this.n,
    required this.title,
    required this.status,
    required this.done,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Card(
      child: ListTile(
        onTap: onTap,
        leading: Text(
          '0$n',
          style: monoStyle.copyWith(
            color: Scope.accent,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(status, style: labelStyle.copyWith(letterSpacing: 0)),
        trailing: Icon(
          done ? Icons.check_circle : Icons.chevron_right,
          color: done ? Scope.accent : Scope.muted,
        ),
      ),
    ),
  );
}
