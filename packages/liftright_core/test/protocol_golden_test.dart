// Cross-language check: the same golden packet is asserted byte-for-byte by
// firmware/test/protocol_test.cpp, so firmware and app cannot drift apart.
import 'dart:typed_data';
import 'package:liftright_core/liftright_core.dart';
import 'package:test/test.dart';

const golden = '2a0005'
    '000000000010a4000000f6ff'
    '000000000010a4000000f6ff'
    '000000000010a4000000f6ff'
    '000000000010a4000000f6ff'
    '000000000010a4000000f6ff';

Uint8List fromHex(String h) => Uint8List.fromList(
    [for (var i = 0; i < h.length; i += 2) int.parse(h.substring(i, i + 2), radix: 16)]);

void main() {
  test('decodes the firmware golden packet', () {
    final p = SensorProtocol.decode(fromHex(golden));
    expect(p.seq, 42);
    expect(p.samples, hasLength(5));
    for (final s in p.samples) {
      expect(s.acc.x, 0);
      expect(s.acc.z, closeTo(9.80665, 1e-3)); // 4096 LSB = 1 g
      expect(s.gyro.x * 180 / 3.141592653589793, closeTo(10.0, 1e-9)); // 164 LSB
      expect(s.gyro.z * 180 / 3.141592653589793, closeTo(-0.6098, 1e-3));
    }
  });

  test('re-encoding reproduces the golden bytes', () {
    final p = SensorProtocol.decode(fromHex(golden));
    final bytes = SensorProtocol.encode(p.seq, p.samples);
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    expect(hex, golden);
  });
}
