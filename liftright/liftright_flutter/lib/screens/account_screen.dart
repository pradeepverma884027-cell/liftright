// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liftright_client/liftright_client.dart' as api;
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../client.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/scope_widgets.dart';
import 'sign_in_screen.dart';

/// Sign-in, sync, consent, sharing (B-04), team (B-05/B-07), server deletion.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Account')),
    body: const SignInScreen(child: _AccountBody()),
  );
}

class _AccountBody extends StatefulWidget {
  const _AccountBody();
  @override
  State<_AccountBody> createState() => _AccountBodyState();
}

class _AccountBodyState extends State<_AccountBody> {
  api.UserSettings? _settings;
  List<api.ShareGrant> _grants = [], _shared = [];
  api.TeamProfile? _team;
  api.TeamAggregate? _agg;
  int? _adminTeamId;
  String? _msg;
  final _code = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _run(Future<void> Function() f) async {
    try {
      await f();
    } on api.LiftRightException catch (e) {
      setState(() => _msg = e.message);
    } catch (e) {
      setState(() => _msg = 'Network error: $e');
    }
  }

  Future<void> _load() => _run(() async {
    final s = await client.account.settings();
    final g = await client.share.myGrants();
    final sh = await client.share.sharedWithMe();
    final t = await client.team.myTeamProfile();
    setState(() {
      _settings = s;
      _grants = g;
      _shared = sh;
      _team = t;
    });
  });

  Future<void> _showCode(String title, String code) => showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SelectableText(
            code,
            style: monoStyle.copyWith(fontSize: 28, color: Scope.accent),
          ),
          const SizedBox(height: 8),
          const Text('Shown once. Hand it over in person.'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('OK'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = _settings;
    final team = _team;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_msg != null)
          Text(_msg!, style: const TextStyle(color: Scope.warn)),
        const SectionHeader('SYNC', 'Session summaries only, never raw data'),
        ListTile(
          title: Text('${app.store.queue.length} waiting'),
          subtitle: Text(
            app.sync?.lastError ??
                (app.sync?.lastSync != null
                    ? 'Last sync ${app.sync!.lastSync}'
                    : 'Not synced yet'),
          ),
          trailing: FilledButton(
            onPressed: () async {
              final n = await app.syncNow();
              setState(() => _msg = 'Uploaded $n sessions');
            },
            child: const Text('SYNC'),
          ),
        ),
        const SectionHeader('CONSENT', 'Version-stamped, change any time'),
        SwitchListTile(
          title: const Text('Include me in team aggregates'),
          subtitle: const Text(
            'Only totals across 5+ people are shown to the team admin.',
          ),
          value: s?.consentAggregates ?? false,
          onChanged: s == null
              ? null
              : (v) => _run(() async {
                  final n = await client.account.setConsent(
                    aggregates: v,
                    research: s.consentResearch,
                  );
                  setState(() => _settings = n);
                }),
        ),
        SwitchListTile(
          title: const Text('Allow anonymised research use'),
          value: s?.consentResearch ?? false,
          onChanged: s == null
              ? null
              : (v) => _run(() async {
                  final n = await client.account.setConsent(
                    aggregates: s.consentAggregates,
                    research: v,
                  );
                  setState(() => _settings = n);
                }),
        ),
        const SectionHeader('SHARE', 'With a coach or physio'),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => _run(() async {
                final c = await client.share.create(scope: 'summary', days: 30);
                await _showCode('Share code (summaries, 30 days)', c.code);
                await _load();
              }),
              child: const Text('SHARE SUMMARIES'),
            ),
            OutlinedButton(
              onPressed: () => _run(() async {
                final c = await client.share.create(
                  scope: 'sessions',
                  days: 30,
                );
                await _showCode(
                  'Share code (with per-rep data, 30 days)',
                  c.code,
                );
                await _load();
              }),
              child: const Text('SHARE WITH REPS'),
            ),
          ],
        ),
        for (final g in _grants)
          ListTile(
            dense: true,
            title: Text(
              '${g.scope} · ${g.granteeId == null ? 'not redeemed' : 'redeemed'}',
            ),
            subtitle: Text(
              g.revokedAt != null
                  ? 'revoked'
                  : 'expires ${g.expiresAt.toLocal().toString().substring(0, 10)}',
            ),
            trailing: g.revokedAt == null
                ? TextButton(
                    onPressed: () => _run(() async {
                      await client.share.revoke(g.id!);
                      await _load();
                    }),
                    child: const Text('Revoke'),
                  )
                : null,
          ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _code,
                decoration: const InputDecoration(
                  labelText: 'Code from a worker or team admin',
                ),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: () => _run(() async {
                await client.share.redeem(_code.text);
                _code.clear();
                await _load();
              }),
              child: const Text('REDEEM'),
            ),
          ],
        ),
        for (final g in _shared)
          ListTile(
            dense: true,
            leading: const Icon(Icons.people_outline),
            title: Text('Shared with you · ${g.scope}'),
            trailing: TextButton(
              onPressed: () => _run(() async {
                final list = await client.share.sessionsFor(g.id!);
                if (!context.mounted) return;
                await showDialog<void>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Shared sessions'),
                    content: SizedBox(
                      width: 400,
                      child: ListView(
                        shrinkWrap: true,
                        children: [
                          for (final s in list)
                            Text(
                              '${s.startedAt.toLocal().toString().substring(0, 16)} · ${s.repCount} reps · '
                              '${s.repCount == 0 ? 100 : (100 * s.repsWithin / s.repCount).round()}% within',
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              child: const Text('View'),
            ),
          ),
        const SectionHeader('TEAM', 'Site profile and aggregates'),
        if (team == null) ...[
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _run(() async {
                    final t = await client.team.join(_code.text);
                    _code.clear();
                    setState(() => _team = t);
                  }),
                  child: const Text('JOIN WITH CODE ABOVE'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _run(() async {
                    final c = await client.team.create('My site');
                    _adminTeamId = c.id;
                    await _showCode('Team join code', c.code);
                    final t = await client.team.join(c.code);
                    setState(() => _team = t);
                  }),
                  child: const Text('CREATE TEAM'),
                ),
              ),
            ],
          ),
        ] else ...[
          ListTile(
            title: Text(team.name),
            subtitle: Text(
              team.version == 0
                  ? 'No threshold profile published'
                  : 'Profile v${team.version}: flexion ${team.flexion ?? '-'}°, twist ${team.twist ?? '-'}°, '
                        'side ${team.lateral ?? '-'}°, speed ${team.speed ?? '-'}°/s',
            ),
            trailing: TextButton(
              onPressed: () => _run(() async {
                await client.team.leave();
                setState(() => _team = null);
              }),
              child: const Text('Leave'),
            ),
          ),
          if (team.version > app.acceptedTeamProfileVersion)
            FilledButton(
              onPressed: () => app.acceptTeamProfile(
                team.version,
                flexion: team.flexion,
                twist: team.twist,
                lateral: team.lateral,
                speed: team.speed,
              ),
              child: Text('ACCEPT PROFILE v${team.version}'),
            ),
          if (_adminTeamId == team.teamId || _agg != null)
            OutlinedButton(
              onPressed: () => _run(() async {
                final a = await client.team.aggregate(
                  team.teamId,
                  windowDays: 28,
                );
                setState(() => _agg = a);
              }),
              child: const Text('VIEW TEAM AGGREGATE (ADMIN)'),
            ),
          if (_agg != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  _agg!.available
                      ? '${_agg!.cohortSize} people · ${_agg!.repCount} reps · ${_agg!.percentWithin!.round()}% within\n'
                            'Flag rates: flexion ${(100 * _agg!.flexionFlagRate!).round()}%, twist ${(100 * _agg!.twistFlagRate!).round()}%, '
                            'side ${(100 * _agg!.lateralFlagRate!).round()}%, speed ${(100 * _agg!.speedFlagRate!).round()}%, '
                            'stoop ${(100 * (_agg!.stoopFlagRate ?? 0)).round()}%'
                      : 'Not available: ${_agg!.reason}',
                ),
              ),
            ),
        ],
        const SectionHeader('DANGER ZONE', 'Server data'),
        ListTile(
          leading: const Icon(Icons.delete_forever, color: Scope.error),
          title: const Text('Delete all my data on the server'),
          onTap: () => _run(() async {
            final n = await client.account.deleteAllMyData();
            setState(() => _msg = 'Deleted $n records from the server');
          }),
        ),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Sign out'),
          onTap: () => client.auth.signOutDevice(),
        ),
      ],
    );
  }
}
