// Host tests for lr_protocol.h:  g++ -std=c++17 -I../liftright_sensor protocol_test.cpp
#include "lr_protocol.h"
#include <cstdio>
#include <cstdlib>
#include <string>
using namespace lr;

static int fails = 0;
#define CHECK(c) do { if (!(c)) { std::printf("FAIL %s:%d %s\n", __FILE__, __LINE__, #c); fails++; } } while (0)

static std::string hex(const uint8_t* p, size_t n) {
  static const char* d = "0123456789abcdef";
  std::string s;
  for (size_t i = 0; i < n; i++) { s += d[p[i] >> 4]; s += d[p[i] & 15]; }
  return s;
}

// Golden packet shared with packages/liftright_core/test/protocol_golden_test.dart
static const char* kGolden =
    "2a0005"
    "000000000010a4000000f6ff"
    "000000000010a4000000f6ff"
    "000000000010a4000000f6ff"
    "000000000010a4000000f6ff"
    "000000000010a4000000f6ff";

int main() {
  // Scaling: 1 g on LSM6DS3 at +-8 g is 1/0.244e-3 = 4098 LSB -> ~4096.
  CHECK(accelToProtocol(4098) == 4096);
  CHECK(accelToProtocol(-4098) == -4096);
  CHECK(accelToProtocol(0) == 0);
  // 10 dps at 35 mdps/LSB = 285.7 LSB -> 164 protocol LSB.
  CHECK(gyroToProtocol(286) == 164);
  CHECK(gyroToProtocol(-17) == -10);   // -0.595 dps -> -9.76 -> -10
  CHECK(gyroToProtocol(32767) == 18808);  // full scale stays in range
  CHECK(clamp16(40000) == 32767 && clamp16(-40000) == -32768);

  // Burst order from the chip is G xyz then XL xyz; protocol is XL then G.
  uint8_t burst[12] = {};
  auto put = [&](int i, int16_t v) { burst[2 * i] = v & 0xff; burst[2 * i + 1] = (uint16_t)v >> 8; };
  put(0, 286); put(1, 0); put(2, -17); put(3, 0); put(4, 0); put(5, 4098);
  Sample s = imu::fromBurst(burst);
  CHECK(s.v[0] == 0 && s.v[1] == 0 && s.v[2] == 4096);
  CHECK(s.v[3] == 164 && s.v[4] == 0 && s.v[5] == -10);

  // Packet layout matches the Dart golden vector.
  Sample g = {{0, 0, 4096, 164, 0, -10}};
  PacketBuilder b;
  uint8_t pkt[kPacketBytes];
  for (int i = 0; i < 42 * 5; i++) b.push(g, pkt);  // advance seq to 42
  bool done = false;
  for (int i = 0; i < 5; i++) done = b.push(g, pkt);
  CHECK(done);
  CHECK(kPacketBytes == 63);
  std::string got = hex(pkt, kPacketBytes);
  if (got != kGolden) std::printf("got    %s\nwanted %s\n", got.c_str(), kGolden);
  CHECK(got == kGolden);
  CHECK(b.seq() == 43);

  // Seq wraps at 16 bits.
  PacketBuilder w;
  for (int i = 0; i < 65536 * 5; i++) w.push(g, pkt);
  CHECK(w.seq() == 0);

  // Queue drops the oldest when full and counts it.
  static PacketQueue q;
  q.clear();
  for (uint16_t i = 0; i < kQueuePackets + 3; i++) { pkt[0] = i & 0xff; pkt[1] = i >> 8; q.push(pkt); }
  CHECK(q.size() == kQueuePackets);
  CHECK(q.dropped() == 3);
  CHECK(q.peek()[0] == 3);
  q.pop();
  CHECK(q.peek()[0] == 4 && q.size() == kQueuePackets - 1);
  while (q.size()) q.pop();
  CHECK(q.peek() == nullptr);

  // Control parsing rejects anything but a single known byte.
  uint8_t op[2] = {0x01, 0x00};
  CHECK(parseControl(op, 1) == kOpStart);
  op[0] = 0x02; CHECK(parseControl(op, 1) == kOpStop);
  op[0] = 0x03; CHECK(parseControl(op, 1) == kOpBlink);
  op[0] = 0x7f; CHECK(parseControl(op, 1) == kOpNone);
  CHECK(parseControl(op, 2) == kOpNone);
  CHECK(parseControl(op, 0) == kOpNone);

  // RateClock: exactly 100 ticks per simulated second with jittery polling,
  // including across the 32-bit micros() wrap.
  for (uint32_t t0 : {0u, 0xFFFFFFFFu - 400000u}) {
    RateClock c;
    c.start(t0);
    int ticks = 0;
    for (uint32_t t = 0; t < 1000000; t += 37 + (t % 7)) if (c.due(t0 + t)) ticks++;
    CHECK(ticks >= 99 && ticks <= 101);
    CHECK(c.skipped() == 0);
  }
  // A 200 ms stall re-anchors instead of bursting 20 samples.
  RateClock c;
  c.start(0);
  c.due(0);
  CHECK(c.due(200000));
  CHECK(c.skipped() == 1);
  CHECK(!c.due(200001));

  if (fails) { std::printf("%d check(s) failed\n", fails); return 1; }
  std::printf("all firmware protocol checks passed\n");
  return 0;
}
