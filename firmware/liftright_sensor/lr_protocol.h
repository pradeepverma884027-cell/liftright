// LiftRight sensor wire protocol — hardware-independent, host-testable.
//
// Must stay byte-identical to SensorProtocol in
// packages/liftright_core/lib/src/summary.dart:
//   notify packet = u16 seq (LE) | u8 count | count x 6 x int16 (LE)
//   sample order  = ax ay az gx gy gz
//   units         = accel 4096 LSB/g, gyro 16.4 LSB/(deg/s)
// Control characteristic (write): 0x01 start, 0x02 stop, 0x03 blink.
#pragma once
#include <stdint.h>
#include <stddef.h>
#include <string.h>

namespace lr {

static const char* const kServiceUuid = "7a1f0001-5c3e-4b8a-9f00-1f7e11f71000";
static const char* const kDataUuid    = "7a1f0002-5c3e-4b8a-9f00-1f7e11f71000";
static const char* const kControlUuid = "7a1f0003-5c3e-4b8a-9f00-1f7e11f71000";

static const uint32_t kSampleHz = 100;
static const uint32_t kSamplePeriodUs = 1000000UL / kSampleHz;
static const uint8_t kSamplesPerPacket = 5;            // 20 packets/s
static const size_t kPacketBytes = 3 + kSamplesPerPacket * 12;  // 63 B
static const size_t kQueuePackets = 32;                // 1.6 s of backlog

enum ControlOp : uint8_t { kOpNone = 0, kOpStart = 0x01, kOpStop = 0x02, kOpBlink = 0x03 };

struct Sample { int16_t v[6]; };  // ax ay az gx gy gz, protocol units

inline int16_t clamp16(int32_t x) {
  return x > 32767 ? 32767 : (x < -32768 ? -32768 : (int16_t)x);
}

// LSM6DS3(TR-C) at FS=+-8 g: 0.244 mg/LSB  -> protocol 4096 LSB/g.
// factor = 0.244e-3 * 4096 = 0.999424  (fixed point Q16: 65498)
inline int16_t accelToProtocol(int16_t raw) {
  int32_t q = (int32_t)raw * 65498;
  return clamp16((q + (q >= 0 ? 32768 : -32768)) / 65536);
}
// LSM6DS3(TR-C) at FS=+-1000 dps: 35 mdps/LSB -> protocol 16.4 LSB/dps.
// factor = 0.035 * 16.4 = 0.574  (Q16: 37618)
inline int16_t gyroToProtocol(int16_t raw) {
  int32_t q = (int32_t)raw * 37618;
  return clamp16((q + (q >= 0 ? 32768 : -32768)) / 65536);
}

inline void put16(uint8_t* p, uint16_t v) { p[0] = v & 0xff; p[1] = v >> 8; }

// Collects samples and emits a packet every kSamplesPerPacket samples.
class PacketBuilder {
 public:
  void reset() { n_ = 0; seq_ = 0; }
  // Returns true when `out` (kPacketBytes) now holds a complete packet.
  bool push(const Sample& s, uint8_t* out) {
    buf_[n_++] = s;
    if (n_ < kSamplesPerPacket) return false;
    put16(out, seq_++);
    out[2] = kSamplesPerPacket;
    for (uint8_t i = 0; i < kSamplesPerPacket; i++)
      for (uint8_t k = 0; k < 6; k++)
        put16(out + 3 + i * 12 + k * 2, (uint16_t)buf_[i].v[k]);
    n_ = 0;
    return true;
  }
  uint16_t seq() const { return seq_; }
 private:
  Sample buf_[kSamplesPerPacket];
  uint8_t n_ = 0;
  uint16_t seq_ = 0;
};

// Fixed ring of packets waiting for the radio. When full, the OLDEST packet is
// dropped: the app sees the seq gap and its SamplePairer resyncs (live
// feedback prefers fresh data over complete data).
class PacketQueue {
 public:
  void clear() { head_ = tail_ = count_ = 0; dropped_ = 0; }
  void push(const uint8_t* pkt) {
    if (count_ == kQueuePackets) { tail_ = (tail_ + 1) % kQueuePackets; count_--; dropped_++; }
    memcpy(slots_[head_], pkt, kPacketBytes);
    head_ = (head_ + 1) % kQueuePackets;
    count_++;
  }
  const uint8_t* peek() const { return count_ ? slots_[tail_] : nullptr; }
  void pop() { if (count_) { tail_ = (tail_ + 1) % kQueuePackets; count_--; } }
  size_t size() const { return count_; }
  uint32_t dropped() const { return dropped_; }
 private:
  uint8_t slots_[kQueuePackets][kPacketBytes];
  size_t head_ = 0, tail_ = 0, count_ = 0;
  uint32_t dropped_ = 0;
};

inline ControlOp parseControl(const uint8_t* data, size_t len) {
  if (len != 1) return kOpNone;
  switch (data[0]) {
    case kOpStart: return kOpStart;
    case kOpStop: return kOpStop;
    case kOpBlink: return kOpBlink;
    default: return kOpNone;
  }
}

// Drift-free fixed-rate scheduler: next deadline advances by the period, not
// from "now", so 100 Hz holds on average even with jittery loop() timing. If
// we fall more than `maxLate` periods behind (e.g. a long BLE event) it
// re-anchors instead of bursting.
class RateClock {
 public:
  void start(uint32_t nowUs) { next_ = nowUs; }
  bool due(uint32_t nowUs, uint32_t maxLate = 5) {
    int32_t late = (int32_t)(nowUs - next_);
    if (late < 0) return false;
    if ((uint32_t)late > maxLate * kSamplePeriodUs) { next_ = nowUs; skipped_++; }
    next_ += kSamplePeriodUs;
    return true;
  }
  uint32_t skipped() const { return skipped_; }
 private:
  uint32_t next_ = 0, skipped_ = 0;
};

// LSM6DS3 / LSM6DS3TR-C register setup (I2C 0x6A on XIAO nRF52840 Sense).
namespace imu {
static const uint8_t kAddr = 0x6A;
static const uint8_t WHO_AM_I = 0x0F;        // 0x69 (DS3) or 0x6A (DS3TR-C)
static const uint8_t CTRL1_XL = 0x10, CTRL2_G = 0x11, CTRL3_C = 0x12;
static const uint8_t OUTX_L_G = 0x22;        // 12 bytes: G xyz then XL xyz
static const uint8_t kCtrl1Xl = 0x6C;  // 416 Hz, +-8 g  (read at 100 Hz)
static const uint8_t kCtrl2G  = 0x68;  // 416 Hz, +-1000 dps
static const uint8_t kCtrl3C  = 0x44;  // BDU=1, IF_INC=1
static const uint8_t kCtrlOff = 0x00;  // power-down

// Convert the 12-byte burst read from OUTX_L_G into a protocol sample.
inline Sample fromBurst(const uint8_t* b) {
  auto r = [&](int i) { return (int16_t)(b[2 * i] | (b[2 * i + 1] << 8)); };
  Sample s;
  for (int k = 0; k < 3; k++) {
    s.v[3 + k] = gyroToProtocol(r(k));
    s.v[k] = accelToProtocol(r(3 + k));
  }
  return s;
}
}  // namespace imu

}  // namespace lr
