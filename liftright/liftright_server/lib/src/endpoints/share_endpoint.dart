import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../util/guard.dart';

/// Worker-controlled sharing with a coach or physio (B-04).
/// The worker creates a grant and gets a one-time code to hand over in person.
/// The grantee redeems it. The worker can revoke at any time; grants expire.
class ShareEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static final redeemLimiter = RateLimiter(10, const Duration(minutes: 10));

  Future<CreatedWithCode> create(Session session,
      {required String scope, int? days}) async {
    days ??= 30;
    final owner = ownerOf(session);
    if (scope != 'summary' && scope != 'sessions') {
      throw fail('invalid', 'scope must be summary or sessions');
    }
    checkRange('days', days, 1, 365);
    final code = newCode();
    final now = DateTime.now().toUtc();
    final g = await ShareGrant.db.insertRow(
        session,
        ShareGrant(
          ownerId: owner,
          codeHash: hashCode256(code),
          scope: scope,
          createdAt: now,
          expiresAt: now.add(Duration(days: days)),
        ));
    return CreatedWithCode(id: g.id!, code: code, expiresAt: g.expiresAt);
  }

  Future<ShareGrant> redeem(Session session, String code) async {
    final me = ownerOf(session);
    redeemLimiter.check(me);
    final g = await ShareGrant.db
        .findFirstRow(session, where: (t) => t.codeHash.equals(hashCode256(code)));
    final now = DateTime.now().toUtc();
    if (g == null ||
        g.revokedAt != null ||
        g.expiresAt.isBefore(now) ||
        (g.granteeId != null && g.granteeId != me)) {
      throw fail('not_found', 'Code invalid, expired or already used');
    }
    if (g.ownerId == me) throw fail('invalid', 'Cannot redeem your own code');
    return ShareGrant.db.updateRow(session, g.copyWith(granteeId: me));
  }

  Future<ShareGrant> revoke(Session session, int grantId) async {
    final owner = ownerOf(session);
    final g = await ShareGrant.db.findById(session, grantId);
    if (g == null || g.ownerId != owner) throw fail('not_found', 'Grant not found');
    return ShareGrant.db
        .updateRow(session, g.copyWith(revokedAt: DateTime.now().toUtc()));
  }

  Future<List<ShareGrant>> myGrants(Session session) async {
    final owner = ownerOf(session);
    return ShareGrant.db.find(session,
        where: (t) => t.ownerId.equals(owner), orderBy: (t) => t.createdAt);
  }

  Future<List<ShareGrant>> sharedWithMe(Session session) async {
    final me = ownerOf(session);
    final now = DateTime.now().toUtc();
    return ShareGrant.db.find(session,
        where: (t) =>
            t.granteeId.equals(me) & t.revokedAt.equals(null) & (t.expiresAt > now));
  }

  /// Sessions visible through an active grant. Scope "summary" strips reps.
  Future<List<LiftSession>> sessionsFor(Session session, int grantId,
      {int? limit}) async {
    final me = ownerOf(session);
    final g = await ShareGrant.db.findById(session, grantId);
    final now = DateTime.now().toUtc();
    if (g == null ||
        g.granteeId != me ||
        g.revokedAt != null ||
        g.expiresAt.isBefore(now)) {
      throw fail('forbidden', 'No active grant');
    }
    final withReps = g.scope == 'sessions';
    return LiftSession.db.find(session,
        where: (t) => t.ownerId.equals(g.ownerId),
        orderByList: (t) => [t.startedAt.desc()],
        limit: (limit ?? 50).clamp(1, 200),
        include: withReps ? LiftSession.include(reps: RepRecord.includeList()) : null);
  }
}
