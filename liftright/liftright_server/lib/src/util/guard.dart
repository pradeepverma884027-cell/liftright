import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// The authenticated user's identifier. Every endpoint is `requireLogin`,
/// so this only throws if that contract is broken.
String ownerOf(Session session) {
  final auth = session.authenticated;
  if (auth == null) throw fail('unauthenticated', 'Sign in required');
  return auth.userIdentifier;
}

LiftRightException fail(String code, String message) =>
    LiftRightException(code: code, message: message);

/// Simple per-user fixed-window rate limiter (T6). In-memory per server
/// instance; good enough for a single-node deployment, swap for Redis when scaled.
class RateLimiter {
  final int maxPerWindow;
  final Duration window;
  final _hits = <String, (DateTime, int)>{};
  RateLimiter(this.maxPerWindow, this.window);

  void check(String key) {
    final now = DateTime.now();
    final cur = _hits[key];
    if (cur == null || now.difference(cur.$1) > window) {
      _hits[key] = (now, 1);
      return;
    }
    if (cur.$2 >= maxPerWindow) {
      throw fail('rate_limited', 'Too many requests, try again later');
    }
    _hits[key] = (cur.$1, cur.$2 + 1);
  }

  void reset() => _hits.clear();
}

final _rng = Random.secure();
const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // no 0/O/1/I

/// Human-typable random code, e.g. "K7QF-M2XA-9PRT" (60 bits).
String newCode() {
  String block() =>
      List.generate(4, (_) => _alphabet[_rng.nextInt(_alphabet.length)]).join();
  return '${block()}-${block()}-${block()}';
}

String normalizeCode(String code) => code.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

String hashCode256(String code) =>
    sha256.convert(utf8.encode(normalizeCode(code))).toString();

void checkRange(String field, num v, num lo, num hi) {
  if (v.isNaN || v < lo || v > hi) {
    throw fail('invalid', '$field out of range [$lo, $hi]: $v');
  }
}
